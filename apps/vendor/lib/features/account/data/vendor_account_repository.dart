import 'vendor_account.dart';

abstract interface class VendorAccountRepository {
  Future<VendorAccount> fetch();

  Future<void> changePassword(String currentPassword, String newPassword);

  Future<void> deleteAccount(String password);
}
