import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/delivery_dto.dart';
import 'call_phone_action.dart';

Future<void> callCustomer(BuildContext context, WidgetRef ref, DeliveryDto delivery) => OrderCall.start(
  context,
  orderId: delivery.orderId,
  counterpart: ChatRole.customer,
  name: delivery.dropoff.recipientName ?? delivery.dropoff.landmark,
  avatarUrl: delivery.customerPhotoUrl,
  phoneNumber: delivery.dropoff.recipientPhone,
  dial: (phoneNumber) => callPhone(context, ref, phoneNumber),
);
