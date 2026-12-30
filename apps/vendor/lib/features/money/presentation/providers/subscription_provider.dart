import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription.dart';
import 'subscription_controller.dart';

final subscriptionProvider = AsyncNotifierProvider.autoDispose<SubscriptionController, Subscription>(
  SubscriptionController.new,
);
