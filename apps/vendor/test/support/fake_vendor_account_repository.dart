import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/account/data/business_status.dart';
import 'package:vendor_app/features/account/data/vendor_account.dart';
import 'package:vendor_app/features/account/data/vendor_account_repository.dart';
import 'package:vendor_app/features/account/data/vendor_permission.dart';

class FakeVendorAccountRepository implements VendorAccountRepository {
  VendorAccount account = const VendorAccount(
    businessName: 'Chez Awa',
    status: BusinessStatus.active,
    permissions: {
      VendorPermission.orderUpdate,
      VendorPermission.locationManage,
      VendorPermission.menuUpdate,
      VendorPermission.menuAvailability,
    },
  );
  ApiException? fetchFailure;
  ApiException? passwordFailure;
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
      businessName: account.businessName,
      status: account.status,
      permissions: account.permissions,
    );
  }
}
