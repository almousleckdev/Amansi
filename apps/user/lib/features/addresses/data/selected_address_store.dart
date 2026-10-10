import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SelectedAddressStore {
  Future<String?> read();
  Future<void> save(String addressId);
  Future<void> clear();
}

class SecureSelectedAddressStore implements SelectedAddressStore {
  SecureSelectedAddressStore({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'amansi.customer.selectedAddressId';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> save(String addressId) => _storage.write(key: _key, value: addressId);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
