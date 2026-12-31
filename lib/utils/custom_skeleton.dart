import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';

class CustomSkeleton extends StatelessWidget {
  final bool enabled;
  final bool onPrimary;
  final Widget child;

  const CustomSkeleton({
    super.key,
    required this.enabled,
    required this.child,
    this.onPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: enabled,
      enableSwitchAnimation: false,
      textBoneBorderRadius: TextBoneBorderRadius(BorderRadius.circular(4)),
      effect: onPrimary
          ? ShimmerEffect(
              baseColor: AppColors.accent,
              highlightColor: AppColors.primary,
            )
          : ShimmerEffect(
              baseColor: AppColors.surfaceSecondary,
              highlightColor: AppColors.surfaceCool,
            ),
      containersColor: onPrimary ? AppColors.accent : AppColors.surfacePrimary,
      child: child,
    );
  }
}
