import 'package:audioplayers/audioplayers.dart';

import '../services/education_tts_service.dart';
import '../services/local_storage_service.dart';

class ReminderAudioPlayer {
  ReminderAudioPlayer._();

  static final ReminderAudioPlayer instance = ReminderAudioPlayer._();

  final AudioPlayer _player = AudioPlayer();

  LocalStorageService? _localStorage;

  bool _initialized = false;
  bool _isMuted = false;

  static const Map<String, String> _soundResources = {
    'Klasik': 'klasik',
    'Digital': 'digital',
    'Melodi': 'melodi',

    'Nada Standar': 'klasik',
    'Melodi Lembut': 'digital',
    'Suara Alam': 'melodi',
  };

  static const String _defaultSoundResource = 'klasik';

  void setLocalStorage(LocalStorageService localStorage) {
    _localStorage = localStorage;
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(1.0);

    _initialized = true;
  }

  String _getSoundResourceName() {
    final savedSound = _localStorage?.getReminderSound();

    if (savedSound == null || savedSound.trim().isEmpty) {
      return _defaultSoundResource;
    }

    return _soundResources[savedSound] ?? _defaultSoundResource;
  }

  Future<void> play() async {
    _isMuted = false;

    try {
      await EducationTtsService.instance.stop();
    } catch (_) {}

    await initialize();

    final soundResource = _getSoundResourceName();

    await _player.stop();
    await _player.setVolume(1.0);

    await _player.play(AssetSource('sounds/$soundResource.mp3'));
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> mute() async {
    _isMuted = true;
    await _player.pause();
  }

  Future<void> unmute() async {
    _isMuted = false;
    await _player.setVolume(1.0);

    try {
      if (_player.state == PlayerState.paused) {
        await _player.resume();
        return;
      }
    } catch (_) {}

    final soundResource = _getSoundResourceName();

    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$soundResource.mp3'));
    } catch (_) {}
  }

  bool get isMuted => _isMuted;

  Future<void> dispose() async {
    await _player.dispose();
    _initialized = false;
  }
}
