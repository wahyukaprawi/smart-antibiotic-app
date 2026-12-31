import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_antibiotic/core/network/api_client.dart';
import 'package:smart_antibiotic/models/antibiotic_category_model.dart';
import 'package:smart_antibiotic/providers/antibiotic_provider.dart';
import 'package:smart_antibiotic/services/antibiotic_service.dart';
import 'package:smart_antibiotic/services/local_storage_service.dart';

class _FakeService extends AntibioticService {
  _FakeService(LocalStorageService storage, this.count)
    : super(
        apiClient: ApiClient(client: http.Client(), localStorage: storage),
      );

  final int count;

  @override
  Future<List<AntibioticCategoryModel>> getCategories() async => [
    for (var i = 0; i < count; i++)
      AntibioticCategoryModel(id: i, name: 'Kategori $i'),
  ];
}

void main() {
  Future<LocalStorageService> storage([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    return LocalStorageService(await SharedPreferences.getInstance());
  }

  test('load pertama memakai jumlah bawaan', () async {
    final local = await storage();
    final provider = AntibioticProvider(
      service: _FakeService(local, 7),
      localStorage: local,
    );
    expect(
      provider.categoryPlaceholderCount,
      AntibioticProvider.defaultPlaceholderCount,
    );
  });

  test('jumlah kategori disimpan dan dipakai sesudahnya', () async {
    final local = await storage();
    await AntibioticProvider(
      service: _FakeService(local, 7),
      localStorage: local,
    ).loadCategories();

    final reopened = AntibioticProvider(
      service: _FakeService(local, 7),
      localStorage: local,
    );
    expect(reopened.categoryPlaceholderCount, 7);
  });

  test('hasil kosong tidak menimpa jumlah terakhir', () async {
    final local = await storage({'antibiotic_category_count': 5});
    final provider = AntibioticProvider(
      service: _FakeService(local, 0),
      localStorage: local,
    );
    await provider.loadCategories();
    expect(provider.categoryPlaceholderCount, 5);
  });
}
