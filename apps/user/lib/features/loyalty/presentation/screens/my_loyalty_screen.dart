import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/customer_loyalty_dto.dart';
import '../providers/customer_loyalty_provider.dart';
import '../widgets/loyalty_gift_card.dart';
import '../widgets/loyalty_progress_card.dart';

class MyLoyaltyScreen extends ConsumerWidget {
  const MyLoyaltyScreen({super.key});

  List<Widget> _content(AppLocalizations l10n, CustomerLoyaltyDto loyalty) {
    if (loyalty.isEmpty) {
      return [AmansiEmptyState(icon: AmansiIcons.loyalty, title: l10n.loyaltyEmpty, message: l10n.loyaltyEmptyMessage)];
    }
    return [
      for (final gift in loyalty.gifts) LoyaltyGiftCard(key: ValueKey(gift.id), gift: gift),
      if (loyalty.gifts.isNotEmpty) AmansiOfferStrip(icon: AmansiIcons.gift, title: l10n.loyaltyHowToUse),
      for (final card in loyalty.cards) LoyaltyProgressCard(key: ValueKey(card.id), card: card),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AmansiAppBar(title: l10n.loyaltyTitle),
      body: ref
          .watch(customerLoyaltyProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(customerLoyaltyProvider)),
            data: (loyalty) => AmansiRefreshableList(
              onRefresh: () => refreshOrExplain(context, () async {
                ref.invalidate(customerLoyaltyProvider);
                await ref.read(customerLoyaltyProvider.future);
              }),
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                for (final item in _content(l10n, loyalty))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    child: item,
                  ),
              ],
            ),
          ),
    );
  }
}
