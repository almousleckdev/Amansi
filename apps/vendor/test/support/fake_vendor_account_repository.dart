import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_account_repository.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';

class FakeVendorAccountRepository implements VendorAccountRepository {
  VendorAccount account = const VendorAccount(
    staffId: 'awa',
    businessName: 'Chez Awa',
    status: BusinessStatus.active,
    permissions: {...VendorPermission.values},
  );
  ApiException? fetchFailure;
  ApiException? passwordFailure;
  ApiException? deletionFailure;
  final List<String> deletions = [];
  int fetches = 0;
  final List<(String, String)> passwordChanges = [];

  @override
  Future<VendorAccount> fetch() async {
    fetches++;
    if (fetchFailure case final failure?) throw failure;
    return account;
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    if (passwordFailure case final failure?) throw failure;
    passwordChanges.add((currentPassword, newPassword));
    account = VendorAccount(
      staffId: account.staffId,
      businessName: account.businessName,
      status: account.status,
      permissions: account.permissions,
    );
  }

  @override
  Future<void> deleteAccount(String password) async {
    if (deletionFailure case final failure?) throw failure;
    deletions.add(password);
  }
}
