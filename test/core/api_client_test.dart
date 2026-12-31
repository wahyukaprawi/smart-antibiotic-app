import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_antibiotic/core/error/api_exception.dart';
import 'package:smart_antibiotic/core/network/api_client.dart';
import 'package:smart_antibiotic/services/local_storage_service.dart';

void main() {
  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorageService(await SharedPreferences.getInstance());
  });

  ApiClient clientWith(MockClientHandler handler) =>
      ApiClient(client: MockClient(handler), localStorage: storage);

  TypeMatcher<ApiException> apiError({required bool serverUnavailable}) =>
      isA<ApiException>().having(
        (e) => e.isServerUnavailable,
        'isServerUnavailable',
        serverUnavailable,
      );

  test('5xx dianggap server gangguan', () {
    final api = clientWith((_) async => http.Response('<html>502</html>', 502));
    expect(api.get('/x'), throwsA(apiError(serverUnavailable: true)));
  });

  test('4xx bukan server gangguan dan membawa pesan backend', () {
    final api = clientWith(
      (_) async => http.Response('{"message":"Nama wajib diisi"}', 422),
    );
    expect(
      api.post('/x', body: {}),
      throwsA(
        apiError(
          serverUnavailable: false,
        ).having((e) => e.message, 'message', 'Nama wajib diisi'),
      ),
    );
  });

  test('server tidak bisa dihubungi dianggap server gangguan', () {
    final api = clientWith((_) => throw const SocketException('down'));
    expect(api.get('/x'), throwsA(apiError(serverUnavailable: true)));
  });

  test('timeout dianggap server gangguan', () async {
    final api = clientWith(
      (_) => Future.delayed(
        const Duration(seconds: 1),
        () => http.Response('{}', 200),
      ),
    );
    await expectLater(
      api.get('/x', timeout: const Duration(milliseconds: 10)),
      throwsA(apiError(serverUnavailable: true)),
    );
  });

  test('tanpa timeout request lambat tetap ditunggu', () async {
    final api = clientWith(
      (_) => Future.delayed(
        const Duration(milliseconds: 50),
        () => http.Response('{"ok":true}', 200),
      ),
    );
    expect(await api.get('/x'), {'ok': true});
  });
}
