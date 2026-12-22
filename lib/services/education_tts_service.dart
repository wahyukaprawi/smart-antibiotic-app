import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

class EducationAudioSection {
  final String title;

  final List<String> lines;

  EducationAudioSection({required this.title, required this.lines});

  int get totalChars => lines.fold(0, (sum, line) => sum + line.length);

  Duration get estimatedDuration =>
      Duration(seconds: (totalChars / 14).ceil().clamp(1, 3600));
}

class EducationTtsService extends ChangeNotifier {
  EducationTtsService._();

  static final EducationTtsService instance = EducationTtsService._();

  static const List<double> speeds = [0.75, 1.0, 1.25, 1.5];

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  List<EducationAudioSection> _sections = [];
  int? _sectionIndex;
  int _lineIndex = 0;
  int _lineCharProgress = 0;
  bool _isPaused = false;
  bool _playAll = false;
  double _speed = 1.0;
  bool _languageAvailable = true;

  int _token = 0;
  int _speakingToken = -1;

  List<EducationAudioSection> get sections => _sections;
  int? get sectionIndex => _sectionIndex;
  int get lineIndex => _lineIndex;
  bool get isActive => _sectionIndex != null;
  bool get isPaused => _isPaused;
  bool get isPlayAll => _playAll;
  double get speed => _speed;
  bool get languageAvailable => _languageAvailable;

  EducationAudioSection? get currentSection =>
      _sectionIndex == null ? null : _sections[_sectionIndex!];

  double get progress {
    final section = currentSection;
    if (section == null || section.totalChars == 0) return 0;

    var done = 0;
    for (var i = 0; i < _lineIndex && i < section.lines.length; i++) {
      done += section.lines[i].length;
    }
    done += _lineCharProgress;

    return (done / section.totalChars).clamp(0.0, 1.0);
  }

  Duration get elapsed {
    final section = currentSection;
    if (section == null) return Duration.zero;
    return section.estimatedDuration * progress;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    await _tts.setSharedInstance(true);
    await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
      IosTextToSpeechAudioCategoryOptions.duckOthers,
    ], IosTextToSpeechAudioMode.spokenAudio);

    final available = await _tts.isLanguageAvailable('id-ID');
    _languageAvailable = available == true || available == 1;
    await _tts.setLanguage('id-ID');
    await _applySpeed();

    _tts.setCompletionHandler(_onLineCompleted);
    _tts.setProgressHandler((text, start, end, word) {
      if (_speakingToken != _token) return;
      _lineCharProgress = end;
      notifyListeners();
    });
    _tts.setErrorHandler((_) {
      if (_speakingToken != _token) return;
      stop();
    });

    _initialized = true;
  }

  Future<void> _applySpeed() => _tts.setSpeechRate(0.5 * _speed);

  void setSections(List<EducationAudioSection> sections) {
    _cancelSpeech();
    _sections = sections;
    _resetPosition();
    notifyListeners();
  }

  Future<void> playSection(int index, {bool playAll = false}) async {
    if (index < 0 || index >= _sections.length) return;

    await _ensureInitialized();

    _sectionIndex = index;
    _lineIndex = 0;
    _lineCharProgress = 0;
    _isPaused = false;
    _playAll = playAll;
    notifyListeners();

    await _speakCurrentLine();
  }

  Future<void> playAll() => playSection(0, playAll: true);

  Future<void> pause() async {
    if (!isActive || _isPaused) return;
    _isPaused = true;
    _lineCharProgress = 0;
    await _cancelSpeech();
    notifyListeners();
  }

  Future<void> resume() async {
    if (!isActive || !_isPaused) return;
    _isPaused = false;
    notifyListeners();
    await _speakCurrentLine();
  }

  Future<void> togglePause() => _isPaused ? resume() : pause();

  Future<void> next() async {
    if (_sectionIndex == null) return;
    final target = _sectionIndex! + 1;
    if (target < _sections.length) {
      await playSection(target, playAll: _playAll);
    }
  }

  Future<void> previous() async {
    if (_sectionIndex == null) return;
    if (_lineIndex > 0 || _sectionIndex == 0) {
      await playSection(_sectionIndex!, playAll: _playAll);
    } else {
      await playSection(_sectionIndex! - 1, playAll: _playAll);
    }
  }

  Future<void> cycleSpeed() async {
    final i = speeds.indexOf(_speed);
    _speed = speeds[(i + 1) % speeds.length];
    await _ensureInitialized();
    await _applySpeed();
    notifyListeners();

    if (isActive && !_isPaused) {
      await _cancelSpeech();
      await _speakCurrentLine();
    }
  }

  Future<void> stop() async {
    await _cancelSpeech();
    _resetPosition();
    notifyListeners();
  }

  void _resetPosition() {
    _sectionIndex = null;
    _lineIndex = 0;
    _lineCharProgress = 0;
    _isPaused = false;
    _playAll = false;
  }

  Future<void> _cancelSpeech() async {
    _token++;
    if (_initialized) await _tts.stop();
  }

  Future<void> _speakCurrentLine() async {
    final section = currentSection;
    if (section == null || _isPaused) return;

    if (_lineIndex >= section.lines.length) {
      _onSectionCompleted();
      return;
    }

    await _cancelSpeech();
    _lineCharProgress = 0;
    _speakingToken = _token;
    notifyListeners();

    await _tts.speak(toSpeech(section.lines[_lineIndex]));
  }

  void _onLineCompleted() {
    if (_speakingToken != _token || _isPaused || !isActive) return;
    _lineIndex++;
    _lineCharProgress = 0;
    _speakCurrentLine();
  }

  void _onSectionCompleted() {
    final index = _sectionIndex;
    if (index != null && _playAll && index + 1 < _sections.length) {
      playSection(index + 1, playAll: true);
    } else {
      stop();
    }
  }

  static String toSpeech(String text) {
    var t = text;
    t = t.replaceAllMapped(
      RegExp(r'(\d)\s*[–-]\s*(\d)'),
      (m) => '${m[1]} sampai ${m[2]}',
    );
    t = t.replaceAll(
      RegExp(r'\bmg\s*/\s*kgBB\b'),
      'miligram per kilogram berat badan',
    );
    t = t.replaceAll(RegExp(r'\bkgBB\b'), 'kilogram berat badan');
    t = t.replaceAll(RegExp(r'\bmg\b'), 'miligram');
    t = t.replaceAll(RegExp(r'\bml\b'), 'mililiter');
    t = t.replaceAll('•', '');
    return t.trim();
  }
}
