import 'package:material_ui/material_ui.dart';
import 'package:smart_antibiotic/utils/app_assets.dart';
import 'package:smart_antibiotic/utils/custom_status_sheet.dart';

class CustomNoConnectionSheet extends StatelessWidget {
  final VoidCallback onConfirm;

  const CustomNoConnectionSheet({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return CustomStatusSheet(
      image: imgNoConnection,
      title: 'Koneksi internetmu terputus',
      message:
          'Periksa kembali koneksi internet dengan cek ulang Paket Data, '
          'WiFi atau Jaringanmu.',
      buttonLabel: 'OK',
      onPressed: onConfirm,
    );
  }
}
