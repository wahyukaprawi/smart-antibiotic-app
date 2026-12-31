import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_antibiotic/core/network/api_client.dart';
import 'package:smart_antibiotic/models/antibiotic_model.dart';
import 'package:smart_antibiotic/providers/antibiotic_provider.dart';
import 'package:smart_antibiotic/screens/education/education_antibiotik_screen.dart';
import 'package:smart_antibiotic/services/antibiotic_service.dart';
import 'package:smart_antibiotic/services/local_storage_service.dart';
import 'package:smart_antibiotic/utils/custom_antibiotik_card.dart';
import 'package:smart_antibiotic/utils/custom_skeleton.dart';

class _FakeService extends AntibioticService {
  _FakeService(LocalStorageService storage)
    : super(
        apiClient: ApiClient(client: http.Client(), localStorage: storage),
      );

  final gate = Completer<void>();

  @override
  Future<List<AntibioticModel>> getAntibioticsByCategory(int categoryId) async {
    await gate.future;
    return [
      AntibioticModel(id: 1, categoryId: categoryId, name: 'Amoksisilin'),
      AntibioticModel(id: 2, categoryId: categoryId, name: 'Ampisilin'),
    ];
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'skeleton daftar antibiotik sesuai jumlah obat kategori tanpa error build',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = LocalStorageService(
        await SharedPreferences.getInstance(),
      );
      final service = _FakeService(storage);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AntibioticProvider(service: service),
          child: const MaterialApp(
            home: EducationAntibiotikScreen(
              categoryId: 1,
              categoryName: 'Penisilin',
              antibioticsCount: 5,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomSkeleton && w.enabled),
        findsWidgets,
      );
      expect(find.byType(CustomAntibiotikCard), findsNWidgets(5));

      service.gate.complete();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(
        find.byWidgetPredicate((w) => w is CustomSkeleton && w.enabled),
        findsNothing,
      );
      expect(find.text('Amoksisilin'), findsOneWidget);
      expect(find.byType(CustomAntibiotikCard), findsNWidgets(2));

      await tester.runAsync(
        () => GoogleFonts.pendingFonts().timeout(
          const Duration(seconds: 3),
          onTimeout: () => [],
        ),
      );
      await tester.pumpAndSettle();
    },
  );
}
