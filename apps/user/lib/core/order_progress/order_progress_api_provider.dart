import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import 'order_progress_api.dart';

final orderProgressApiProvider = Provider<OrderProgressApi>((ref) => OrderProgressApi(ref.watch(apiClientProvider)));
