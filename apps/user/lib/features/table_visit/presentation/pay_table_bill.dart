import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/network_providers.dart';
import '../../payment/presentation/screens/payment_screen.dart';
import '../application/table_share.dart';
import 'providers/table_visit_provider.dart';

Future<bool> payTableBill(BuildContext context, String visitId, TableShare share) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final visits = container.read(tableVisitRepositoryProvider);
  try {
    final started = await visits.startPayment(visitId, share);
    final payment = started.openPayment;
    if (payment == null || !navigator.mounted) return false;
    final paid = await navigator.push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PaymentScreen(
          orderId: payment.id,
          total: payment.amount,
          deadline: payment.deadline,
          onPaid: (context, _) => Navigator.of(context).pop(true),
        ),
      ),
    );
    if (paid != true) unawaited(_letGo(() => visits.cancelPayment(visitId)));
    return paid ?? false;
  } finally {
    container.invalidate(tableVisitProvider(visitId));
  }
}

Future<void> _letGo(Future<void> Function() cancel) async {
  try {
    await cancel();
  } on ApiException {
    return;
  }
}
