import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'rider_tab.dart';

final riderTabProvider = StateProvider<RiderTab>((ref) => RiderTab.home);
