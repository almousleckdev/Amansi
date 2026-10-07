import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/earnings_period.dart';

final earningsPeriodProvider = StateProvider<EarningsPeriod>((ref) => EarningsPeriod.today);
