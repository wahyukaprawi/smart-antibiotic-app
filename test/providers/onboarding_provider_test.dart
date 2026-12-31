import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_antibiotic/core/network/api_client.dart';
import 'package:smart_antibiotic/providers/onboarding_provider.dart';
import 'package:smart_antibiotic/services/local_storage_service.dart';
import 'package:smart_antibiotic/services/user_service.dart';

void main() {
  late LocalStorageService storage;

  Future<OnboardingProvider> providerWith(
    MockClientHandler handler, {
    String? uuid = 'u-1',
  }) async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorageService(await SharedPreferences.getInstance());
    if (uuid != null) await storage.saveUserUuid(uuid);
    final api = ApiClient(client: MockClient(handler), localStorage: storage);
    return OnboardingProvider(
      userService: UserService(apiClient: api, localStorage: storage),
    );
  }

  test('terdaftar', () async {
    final provider = await providerWith(
      (_) async => http.Response('{"is_registered":true}', 200),
    );
    expect(await provider.checkRegistration(), RegistrationStatus.registered);
  });

  test('belum terdaftar menghapus uuid lokal', () async {
    final provider = await providerWith(
      (_) async => http.Response('{"is_registered":false}', 200),
    );
    expect(
      await provider.checkRegistration(),
      RegistrationStatus.notRegistered,
    );
    expect(storage.getUserUuid(), isNull);
  });

  test('server mati tidak menganggap user baru dan uuid tetap ada', () async {
    final provider = await providerWith(
      (_) async => http.Response('Bad Gateway', 502),
    );
    expect(
      await provider.checkRegistration(),
      RegistrationStatus.serverUnavailable,
    );
    expect(storage.getUserUuid(), 'u-1');
  });

  test('server tidak bisa dihubungi saat cek registrasi', () async {
    final provider = await providerWith(
      (_) => throw const SocketException('down'),
    );
    expect(
      await provider.checkRegistration(),
      RegistrationStatus.serverUnavailable,
    );
  });

  test('tanpa uuid langsung belum terdaftar tanpa memanggil server', () async {
    var calls = 0;
    final provider = await providerWith((_) async {
      calls++;
      return http.Response('{}', 200);
    }, uuid: null);
    expect(
      await provider.checkRegistration(),
      RegistrationStatus.notRegistered,
    );
    expect(calls, 0);
  });

  test('daftar gagal karena server mati menandai server gangguan', () async {
    final provider = await providerWith(
      (_) async => http.Response('', 503),
      uuid: null,
    );
    final ok = await provider.submitOnboarding(
      name: 'budi',
      reminderType: 'alarm',
      reminderSound: 'klasik',
    );
    expect(ok, isFalse);
    expect(provider.isServerUnavailable, isTrue);
  });

  test('daftar gagal validasi bukan server gangguan', () async {
    final provider = await providerWith(
      (_) async => http.Response('{"message":"Nama tidak valid"}', 422),
      uuid: null,
    );
    await provider.submitOnboarding(
      name: 'budi',
      reminderType: 'alarm',
      reminderSound: 'klasik',
    );
    expect(provider.isServerUnavailable, isFalse);
    expect(provider.errorMessage, 'Nama tidak valid');
  });
}
