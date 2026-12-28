import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_details_change.dart';
import '../../data/order_dto.dart';
import '../providers/order_tracking_provider.dart';
import '../widgets/edit_delivery_details_sheet.dart';

Future<void> editDeliveryDetails(BuildContext context, WidgetRef ref, OrderDto order) async {
  final change = await showAmansiModalSheet<DeliveryDetailsChange>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => EditDeliveryDetailsSheet(order: order),
  );
  if (change == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(orderRepositoryProvider).changeDeliveryDetails(order.id, change);
    ref.invalidate(orderTrackingProvider(order.id));
    if (context.mounted) showAmansiMessage(context, l10n.trackingEditSaved, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    ref.invalidate(orderTrackingProvider(order.id));
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
