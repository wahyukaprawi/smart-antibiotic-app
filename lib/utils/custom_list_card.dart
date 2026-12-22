import 'package:material_ui/material_ui.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/app_text.dart';

class CustomListCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget image;
  final Color color;
  final int subtitleMaxLines;

  final TextStyle? titleStyle;

  final TextStyle? subtitleStyle;

  final Widget? content;

  final CrossAxisAlignment crossAxisAlignment;

  final Color? backgroundColor;

  const CustomListCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.image,
    required this.color,
    this.subtitleMaxLines = 2,
    this.titleStyle,
    this.subtitleStyle,
    this.content,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(padding: const EdgeInsets.all(8), child: image),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      titleStyle ??
                      AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style:
                        subtitleStyle ??
                        AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (content != null) ...[const SizedBox(height: 4), content!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
