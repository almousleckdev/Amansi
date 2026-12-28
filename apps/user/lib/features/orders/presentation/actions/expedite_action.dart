import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/order_tracking_provider.dart';

Future<void> expediteOrder(BuildContext context, WidgetRef ref, String orderId) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(orderRepositoryProvider).requestExpedite(orderId);
    ref.invalidate(orderTrackingProvider(orderId));
    if (context.mounted) showAmansiMessage(context, l10n.trackingExpediteSent, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
