import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_antibiotic/utils/app_colors.dart';
import 'package:smart_antibiotic/utils/custom_server_error_sheet.dart';

Finder buttonSurface(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (widget) => widget is Material && widget.color == AppColors.primary,
  ),
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> open(
    WidgetTester tester, {
    required String label,
    bool isDismissible = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => CustomServerErrorSheet.show(
              context,
              buttonLabel: label,
              isDismissible: isDismissible,
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();
  }

  testWidgets('tombol Kembali menutup sheet', (tester) async {
    await open(tester, label: 'Kembali');
    expect(find.text('Server sedang gangguan'), findsOneWidget);
    expect(buttonSurface('Kembali'), findsOneWidget);

    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Server sedang gangguan'), findsNothing);
  });

  testWidgets('versi splash tidak tertutup saat area gelap ditekan', (
    tester,
  ) async {
    await open(tester, label: 'Coba lagi', isDismissible: false);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Server sedang gangguan'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Server sedang gangguan'), findsNothing);
  });
}
