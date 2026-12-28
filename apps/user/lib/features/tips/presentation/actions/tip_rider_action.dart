import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../payment/data/card_payment_outcome.dart';
import '../../../payment/presentation/providers/payment_providers.dart';
import '../../data/order_tip_status_dto.dart';
import '../../data/tip_status.dart';
import '../providers/order_tip_status_provider.dart';
import '../providers/tip_history_controller.dart';
import '../widgets/tip_amount_sheet.dart';

const _confirmationAttempts = 15;
const _confirmationInterval = Duration(seconds: 1);

Future<void> tipRider(BuildContext context, WidgetRef ref, String orderId, OrderTipStatusDto status) async {
  final amount = await showAmansiModalSheet<int>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (_) => TipAmountSheet(
      minMinorUnits: status.minAmountMinorUnits,
      maxMinorUnits: status.maxAmountMinorUnits,
      currency: status.currency,
    ),
  );
  if (amount == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    final started = await ref.read(tipRepositoryProvider).start(orderId, amount);
    final publishableKey = started.publishableKey;
    if (publishableKey == null) {
      if (context.mounted) showAmansiMessage(context, l10n.paymentUnavailable, tone: AmansiMessageTone.error);
      return;
    }
    final result = await ref
        .read(cardPaymentLauncherProvider)
        .pay(
          publishableKey: publishableKey,
          clientSecret: started.clientSecret,
          merchantName: l10n.paymentCardMerchantName,
        );
    if (!context.mounted) return;
    switch (result.outcome) {
      case CardPaymentOutcome.cancelled:
        return;
      case CardPaymentOutcome.failed:
        showAmansiMessage(context, result.failureMessage ?? l10n.paymentFailed, tone: AmansiMessageTone.error);
      case CardPaymentOutcome.succeeded:
        await _awaitConfirmation(context, ref, orderId, l10n);
    }
  } on ApiException catch (error) {
    ref.invalidate(orderTipStatusProvider(orderId));
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}

Future<void> _awaitConfirmation(BuildContext context, WidgetRef ref, String orderId, AppLocalizations l10n) async {
  for (var attempt = 0; attempt < _confirmationAttempts; attempt++) {
    final tip = await ref.read(tipRepositoryProvider).confirm(orderId);
    if (tip.status == TipStatus.captured) {
      ref.invalidate(orderTipStatusProvider(orderId));
      ref.invalidate(tipHistoryProvider);
      if (context.mounted) showAmansiMessage(context, l10n.tipThanks, tone: AmansiMessageTone.success);
      return;
    }
    if (tip.status == TipStatus.failed) {
      if (context.mounted) showAmansiMessage(context, l10n.paymentFailed, tone: AmansiMessageTone.error);
      return;
    }
    await Future<void>.delayed(_confirmationInterval);
  }
  ref.invalidate(orderTipStatusProvider(orderId));
  if (context.mounted) showAmansiMessage(context, l10n.paymentPending, tone: AmansiMessageTone.warning);
}
