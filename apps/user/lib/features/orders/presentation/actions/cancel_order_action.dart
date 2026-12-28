import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/active_order_id_provider.dart';
import '../providers/order_history_provider.dart';
import '../providers/order_tracking_provider.dart';
import '../widgets/cancel_order_sheet.dart';

Future<void> cancelOrder(BuildContext context, WidgetRef ref, String orderId) async {
  final l10n = AppLocalizations.of(context);
  final reason = await showCancelOrderSheet(context);
  if (reason == null || !context.mounted) return;
  try {
    await ref.read(orderRepositoryProvider).cancel(orderId, reason);
    ref.invalidate(orderTrackingProvider(orderId));
    ref.invalidate(activeOrderIdProvider);
    ref.invalidate(orderHistoryProvider);
    if (context.mounted) showAmansiMessage(context, l10n.trackingCancelDone, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    ref.invalidate(orderTrackingProvider(orderId));
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
