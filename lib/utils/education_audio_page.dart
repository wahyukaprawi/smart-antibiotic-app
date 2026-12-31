import 'package:material_ui/material_ui.dart';

import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';
import 'package:smart_antibiotic/utils/custom_audio_player_bar.dart';

mixin EducationAudioPage<T extends StatefulWidget> on State<T> {
  final EducationTtsService audio = EducationTtsService.instance;

  late final AppLifecycleListener _lifecycleListener;
  List<GlobalKey> _sectionKeys = [];
  int? _lastSection;
  bool _languageWarningShown = false;

  String get audioPageTitle;

  List<EducationAudioSection> buildAudioSections();

  static String withoutCitation(String text) {
    return text.replaceAll(RegExp(r'\s*\([^()]*,\s*\d{4}[^()]*\)'), '').trim();
  }

  void initAudio() {
    audio.addListener(_onAudioChanged);
    _lifecycleListener = AppLifecycleListener(
      onHide: audio.pause,
      onPause: audio.pause,
    );
  }

  void prepareAudio() {
    final sections = buildAudioSections();
    _sectionKeys = List.generate(sections.length, (_) => GlobalKey());
    audio.setSections(sections);
  }

  void disposeAudio() {
    _lifecycleListener.dispose();
    audio.removeListener(_onAudioChanged);
    audio.stop();
  }

  void toggleListenAll() {
    if (audio.isActive) {
      audio.stop();
    } else {
      audio.playAll();
    }
  }

  void _onAudioChanged() {
    final index = audio.sectionIndex;
    if (index != _lastSection) {
      _lastSection = index;
      if (index != null && index < _sectionKeys.length) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final context = _sectionKeys[index].currentContext;
          if (context != null && context.mounted) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: 0.1,
            );
          }
        });
      }
    }

    if (audio.isActive &&
        !audio.languageAvailable &&
        !_languageWarningShown &&
        mounted) {
      _languageWarningShown = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Suara Bahasa Indonesia belum terpasang di HP ini. '
            'Pasang lewat Pengaturan > Text-to-speech.',
          ),
        ),
      );
    }
  }

  Widget buildAudioBody({
    required Widget Function(double bottomPadding) builder,
  }) {
    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        return Stack(
          children: [
            Positioned.fill(child: builder(audio.isActive ? 150 : 0)),
            if (audio.isActive)
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: SafeArea(
                  top: false,
                  child: CustomAudioPlayerBar(
                    service: audio,
                    subtitle: audioPageTitle,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget buildListenCard() {
    final sections = audio.sections;
    final total = sections.fold<Duration>(
      Duration.zero,
      (sum, section) => sum + section.estimatedDuration,
    );
    final isPlaying = audio.isActive;

    return Semantics(
      button: true,
      label: isPlaying ? 'Berhenti membacakan' : 'Dengarkan materi ini',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          onTap: sections.isEmpty ? null : toggleListenAll,
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceAccent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying
                        ? Icons.volume_up_rounded
                        : Icons.headphones_rounded,
                    size: 22,
                    color: AppColors.textWhite,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPlaying
                            ? 'Sedang dibacakan…'
                            : 'Dengarkan materi ini',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${sections.length} bagian · ± '
                        '${CustomAudioPlayerBar.formatDuration(total)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (isPlaying)
                  Container(
                    height: 32,
                    padding: const EdgeInsets.only(left: 8, right: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfacePrimary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.stop_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Berhenti',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.surfacePrimary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      size: 22,
                      color: AppColors.primaryDark,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool isCurrentAudioSection(int index) => audio.sectionIndex == index;

  Widget audioSection(
    int index, {
    required Widget child,
    double borderRadius = 14,
  }) {
    final isCurrent = audio.sectionIndex == index;
    final key = index < _sectionKeys.length ? _sectionKeys[index] : null;

    return KeyedSubtree(
      key: key,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: audio.isActive && !isCurrent
            ? () => audio.playSection(index, playAll: audio.isPlayAll)
            : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -5,
              top: -5,
              right: -5,
              bottom: -5,
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.surfaceAccent
                        : AppColors.surfaceAccent.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(borderRadius + 5),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
