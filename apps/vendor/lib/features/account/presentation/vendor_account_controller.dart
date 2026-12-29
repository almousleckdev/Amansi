import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import '../data/vendor_account.dart';

class VendorAccountController extends AutoDisposeAsyncNotifier<VendorAccount> {
  @override
  Future<VendorAccount> build() => ref.watch(vendorAccountRepositoryProvider).fetch();

  Future<void> refresh() async {
    final link = ref.keepAlive();
    try {
      state = AsyncData(await ref.read(vendorAccountRepositoryProvider).fetch());
    } finally {
      link.close();
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await ref.read(vendorAccountRepositoryProvider).changePassword(currentPassword, newPassword);
    ref.invalidateSelf();
  }
}
