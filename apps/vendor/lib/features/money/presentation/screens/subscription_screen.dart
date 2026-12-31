import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_links_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/subscription_provider.dart';
import '../../../../core/widgets/muted_note.dart';
import '../widgets/money_sections.dart';
import '../widgets/subscription_card.dart';
import '../widgets/subscription_payments_card.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.subscriptionTitle),
      body: MoneySections(
        answer: ref.watch(subscriptionProvider),
        onRetry: () => ref.invalidate(subscriptionProvider),
        onRefresh: ref.read(subscriptionProvider.notifier).refreshQuietly,
        sections: (subscription) => [
          SubscriptionCard(subscription: subscription),
          MutedNote(l10n.howToPaySubscription),
          AmansiButton(
            label: l10n.contactAction,
            secondary: true,
            onPressed: () => ref.read(appLinksProvider).openHelp(context, contactOnly: true),
          ),
          SubscriptionPaymentsCard(payments: subscription.payments),
        ],
      ),
    );
  }
}
