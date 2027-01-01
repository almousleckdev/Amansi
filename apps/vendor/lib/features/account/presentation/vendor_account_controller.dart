import 'package:amansi_network/amansi_network.dart';
import '../../../core/providers/network_providers.dart';
import '../data/vendor_account.dart';

class VendorAccountController extends RefreshableController<VendorAccount> {
  @override
  Future<VendorAccount> load() => ref.read(vendorAccountRepositoryProvider).fetch();

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await ref.read(vendorAccountRepositoryProvider).changePassword(currentPassword, newPassword);
    ref.invalidateSelf();
  }
}
