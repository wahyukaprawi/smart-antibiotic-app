import 'package:material_ui/material_ui.dart';

import 'package:smart_antibiotic/services/education_tts_service.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';

class CustomAudioPlayerBar extends StatelessWidget {
  final EducationTtsService service;
  final String subtitle;

  const CustomAudioPlayerBar({
    super.key,
    required this.service,
    required this.subtitle,
  });

  static String formatDuration(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  static String formatSpeed(double speed) {
    final text = speed == speed.roundToDouble()
        ? speed.toStringAsFixed(0)
        : speed.toString();
    return '${text.replaceAll('.', ',')}x';
  }

  @override
  Widget build(BuildContext context) {
    final section = service.currentSection;
    if (section == null) return const SizedBox.shrink();

    final index = service.sectionIndex! + 1;
    final total = service.sections.length;
    final time =
        '${formatDuration(service.elapsed)} / ${formatDuration(section.estimatedDuration)}';
    final meta = service.isPlayAll ? 'Bagian $index dari $total · $time' : time;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePrimary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            blurRadius: 24,
            color: const Color(0xFF1F3F52).withValues(alpha: 0.22),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: service.progress,
            minHeight: 4,
            backgroundColor: AppColors.surfaceAccent,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 6, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${section.title} · $subtitle',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        meta,
                        style: AppTextStyles.labelMedium.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Ubah kecepatan',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: service.cycleSpeed,
                    child: Container(
                      height: 32,
                      constraints: const BoxConstraints(minWidth: 56),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        formatSpeed(service.speed),
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pemutar',
                  onPressed: service.stop,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Bagian sebelumnya',
                  iconSize: 28,
                  onPressed: service.previous,
                  icon: const Icon(
                    Icons.skip_previous_rounded,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(width: 20),
                Semantics(
                  button: true,
                  label: service.isPaused ? 'Lanjutkan' : 'Jeda',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: service.togglePause,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        service.isPaused
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        color: AppColors.textWhite,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(
                  tooltip: 'Bagian berikutnya',
                  iconSize: 28,
                  onPressed: service.next,
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    color: Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
