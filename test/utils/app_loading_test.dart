import 'package:flutter_test/flutter_test.dart';
import 'package:smart_antibiotic/utils/app_loading.dart';

void main() {
  testWidgets('data cepat tetap ditahan sampai minimum', (tester) async {
    var done = false;
    withMinLoading(() async => 1).then((_) => done = true);

    await tester.pump(shimmerMinDuration - const Duration(milliseconds: 1));
    expect(done, isFalse);

    await tester.pump(const Duration(milliseconds: 1));
    expect(done, isTrue);
  });

  testWidgets('data lambat selesai mengikuti data', (tester) async {
    int? result;
    withMinLoading(() => Future.delayed(const Duration(seconds: 2), () => 7))
        .then((value) => result = value);

    await tester.pump(shimmerMinDuration);
    expect(result, isNull);

    await tester.pump(const Duration(milliseconds: 1700));
    expect(result, 7);
  });

  testWidgets('error tetap diteruskan setelah minimum', (tester) async {
    Object? error;
    withMinLoading<int>(() async => throw StateError('gagal'))
        .catchError((Object e) {
          error = e;
          return 0;
        });

    await tester.pump(const Duration(milliseconds: 100));
    expect(error, isNull);

    await tester.pump(shimmerMinDuration);
    expect(error, isA<StateError>());
  });
}
