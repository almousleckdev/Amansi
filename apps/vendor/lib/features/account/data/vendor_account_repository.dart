import 'vendor_account.dart';

abstract interface class VendorAccountRepository {
  Future<VendorAccount> fetch();

  Future<void> changePassword(String currentPassword, String newPassword);
}
