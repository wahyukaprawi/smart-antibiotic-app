import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smart_antibiotic/providers/connectivity_provider.dart';
import 'package:smart_antibiotic/utils/custom_no_connection_sheet.dart';

class CustomNoConnectionOverlay extends StatelessWidget {
  static const Duration duration = Duration(milliseconds: 250);

  final Widget child;

  const CustomNoConnectionOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final visible = context.select<ConnectivityProvider, bool>(
      (provider) => provider.showNoConnection,
    );
    final dismiss = context.read<ConnectivityProvider>().dismiss;

    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !visible,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: duration,
              child: GestureDetector(
                onTap: dismiss,
                child: const ColoredBox(color: Colors.black54),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            ignoring: !visible,
            child: AnimatedSlide(
              offset: visible ? Offset.zero : const Offset(0, 1),
              duration: duration,
              curve: Curves.easeOutCubic,
              child: ExcludeSemantics(
                excluding: !visible,
                child: CustomNoConnectionSheet(onConfirm: dismiss),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
