import 'package:amansi_calls/amansi_calls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_progress_api_provider.dart';
import 'order_progress_display_provider.dart';
import 'order_progress_registration.dart';

final orderProgressRegistrationProvider = Provider<OrderProgressRegistration>(
  (ref) => OrderProgressRegistration(
    api: ref.watch(orderProgressApiProvider),
    display: ref.watch(orderProgressDisplayProvider),
    environment: ApplePushEnvironment.current,
  ),
);
