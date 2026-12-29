import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'vendor_tab.dart';

final vendorTabProvider = StateProvider<VendorTab>((ref) => VendorTab.orders);
