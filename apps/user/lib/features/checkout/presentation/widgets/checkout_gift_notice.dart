import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/checkout_gift_state.dart';
import '../providers/checkout_providers.dart';

class CheckoutGiftNotice extends ConsumerWidget {
  const CheckoutGiftNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final gift = ref.watch(checkoutQuoteProvider).valueOrNull?.gift;
    if (gift == null) return const SizedBox.shrink();
    final missing = gift.missingFood?.format(Localizations.localeOf(context).languageCode) ?? '';
    final (title, detail) = switch (gift.state) {
      CheckoutGiftState.used => (l10n.checkoutGiftUsed(gift.dishName), null),
      CheckoutGiftState.dishNotOrdered => (l10n.checkoutGiftWaiting(gift.dishName), l10n.checkoutGiftAddDish),
      CheckoutGiftState.notEnoughFood => (l10n.checkoutGiftWaiting(gift.dishName), l10n.checkoutGiftAddFood(missing)),
      CheckoutGiftState.betterDiscount => (l10n.checkoutGiftWaiting(gift.dishName), l10n.checkoutGiftKept),
      null => (null, null),
    };
    if (title == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
      child: AmansiOfferStrip(icon: AmansiIcons.gift, title: title, detail: detail),
    );
  }
}
