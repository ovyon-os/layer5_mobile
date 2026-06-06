import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

SharedPreferences createMockPrefs([Map<String, Object>? initial]) {
  return SharedPreferences.mockStorage(initial ?? {});
}

class MockSecureStorage extends FlutterSecureStorage {
  final _store = <String, String>{};

  @override
  Future<void> write({required String key, String? value}) async {
    if (value != null) _store[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => _store[key];

  @override
  Future<void> delete({required String key}) async => _store.remove(key);

  @override
  Future<void> deleteAll() async => _store.clear();
}
