import 'dart:async';

import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/push/alert_presenter_provider.dart';
import '../../../../core/push/customer_push_types.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_stage.dart';
import '../providers/active_order_id_provider.dart';
import '../providers/announced_arrivals_provider.dart';
import '../providers/order_tracking_provider.dart';

class ArrivalAlert extends ConsumerWidget {
  const ArrivalAlert({super.key, required this.child});

  final Widget child;

  void _announce(BuildContext context, WidgetRef ref, String orderId) {
    if (!ref.read(announcedArrivalsProvider).add(orderId)) return;
    final l10n = AppLocalizations.of(context);
    unawaited(
      ref
          .read(alertPresenterProvider)
          .show(
            PushTap(
              type: CustomerPushTypes.riderArrived,
              orderId: orderId,
              title: l10n.arrivalAlertTitle,
              body: l10n.arrivalAlertMessage,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderId = ref.watch(activeOrderIdProvider).valueOrNull;
    if (orderId != null) {
      ref.listen(orderTrackingProvider(orderId), (previous, next) {
        final before = previous?.valueOrNull?.stage;
        final after = next.valueOrNull?.stage;
        if (before == null || before == after || after != OrderStage.riderArrived) return;
        _announce(context, ref, orderId);
      });
    }
    return child;
  }
}
