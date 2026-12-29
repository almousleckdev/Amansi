import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vendor_account.dart';
import 'vendor_account_controller.dart';

final vendorAccountProvider = AsyncNotifierProvider.autoDispose<VendorAccountController, VendorAccount>(
  VendorAccountController.new,
);
