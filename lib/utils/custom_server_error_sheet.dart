import 'package:material_ui/material_ui.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';
import 'package:smart_antibiotic/utils/custom_status_sheet.dart';

class CustomServerErrorSheet extends StatelessWidget {
  final String buttonLabel;
  final VoidCallback onPressed;

  const CustomServerErrorSheet({
    super.key,
    required this.buttonLabel,
    required this.onPressed,
  });

  static Future<void> show(
    BuildContext context, {
    required String buttonLabel,
    bool isDismissible = true,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => CustomServerErrorSheet(
        buttonLabel: buttonLabel,
        onPressed: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusSheet(
      image: imgServerError,
      title: 'Server sedang gangguan',
      message: 'Kami sedang memperbaikinya. Coba lagi dalam beberapa saat ya.',
      buttonLabel: buttonLabel,
      onPressed: onPressed,
    );
  }
}
