
abstract class SelectedAddressStore {
  Future<String?> read();
  Future<void> save(String addressId);
  Future<void> clear();
}
