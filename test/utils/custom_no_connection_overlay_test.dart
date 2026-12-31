import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smart_antibiotic/providers/connectivity_provider.dart';
import 'package:smart_antibiotic/utils/custom_no_connection_overlay.dart';

void main() {
  const title = 'Koneksi internetmu terputus';
  late StreamController<bool> controller;
  late ConnectivityProvider provider;

  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pump(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    controller = StreamController<bool>.broadcast();
    provider = ConnectivityProvider(watchConnection: () => controller.stream)
      ..start();
    addTearDown(() async {
      provider.dispose();
      await controller.close();
    });
    var taps = 0;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          builder: (context, child) => CustomNoConnectionOverlay(child: child!),
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, setState) => TextButton(
                  onPressed: () => setState(() => taps++),
                  child: Text('Halaman $taps'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pump();
  }

  Future<void> emit(WidgetTester tester, bool online) async {
    controller.add(online);
    await tester.pump();
    await tester.pump();
    await tester.pump(CustomNoConnectionOverlay.duration);
  }

  testWidgets('offline memunculkan sheet, online menutupnya otomatis', (
    tester,
  ) async {
    await pump(tester);
    await emit(tester, true);
    expect(find.text(title).hitTestable(), findsNothing);

    await emit(tester, false);
    expect(find.text(title).hitTestable(), findsOneWidget);
    await tester.tap(find.text('Halaman 0'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Halaman 0'), findsOneWidget);

    await emit(tester, true);
    expect(find.text(title).hitTestable(), findsNothing);
    await tester.tap(find.text('Halaman 0'));
    await tester.pumpAndSettle();
    expect(find.text('Halaman 1'), findsOneWidget);
  });

  testWidgets('tombol OK menutup sheet', (tester) async {
    await pump(tester);
    await emit(tester, false);

    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(CustomNoConnectionOverlay.duration);

    expect(find.text(title).hitTestable(), findsNothing);
    expect(provider.isDismissed, isTrue);
  });
}
