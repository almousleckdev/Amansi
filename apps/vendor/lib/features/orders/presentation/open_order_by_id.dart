import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import 'open_order_details.dart';

Future<void> openOrderById(BuildContext context, WidgetRef ref, String orderId) async {
  final order = await ref.read(orderRepositoryProvider).fetch(orderId);
  if (context.mounted) openOrderDetails(context, order);
}
