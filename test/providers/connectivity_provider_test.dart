import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_antibiotic/providers/connectivity_provider.dart';

void main() {
  late StreamController<bool> controller;
  late ConnectivityProvider provider;

  setUp(() {
    controller = StreamController<bool>.broadcast();
    provider = ConnectivityProvider(watchConnection: () => controller.stream)
      ..start();
  });

  tearDown(() async {
    provider.dispose();
    await controller.close();
  });

  Future<void> emit(bool online) async {
    controller.add(online);
    await Future<void>.delayed(Duration.zero);
  }

  test('offline menampilkan sheet, online menyembunyikannya', () async {
    await emit(true);
    expect(provider.showNoConnection, isFalse);

    await emit(false);
    expect(provider.showNoConnection, isTrue);

    await emit(true);
    expect(provider.showNoConnection, isFalse);
  });

  test('OK menutup sheet sampai offline berikutnya', () async {
    await emit(false);
    provider.dismiss();
    expect(provider.showNoConnection, isFalse);

    await emit(false);
    expect(provider.showNoConnection, isFalse);

    await emit(true);
    await emit(false);
    expect(provider.showNoConnection, isTrue);
  });

  test('dismiss saat online tidak memberi notifikasi', () {
    var notified = 0;
    provider
      ..addListener(() => notified++)
      ..dismiss();
    expect(notified, 0);
  });

  test('waitUntilOnline selesai saat koneksi kembali', () async {
    await emit(false);
    var done = false;
    unawaited(provider.waitUntilOnline().then((_) => done = true));
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);

    await emit(true);
    expect(done, isTrue);
  });
}
