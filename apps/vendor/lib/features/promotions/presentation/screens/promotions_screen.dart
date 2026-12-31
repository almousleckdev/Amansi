import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/offer_kind.dart';
import '../providers/offer_list_providers.dart';
import '../widgets/offer_card.dart';
import '../words/offer_kind_words.dart';
import 'offer_details_screen.dart';
import 'offer_form_screen.dart';

class PromotionsScreen extends ConsumerStatefulWidget {
  const PromotionsScreen({super.key});

  @override
  ConsumerState<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends ConsumerState<PromotionsScreen> {
  OfferKind _kind = OfferKind.promotion;

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = offerListProviders[_kind]!;
    final canChange = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.promotionManage) ?? false),
    );
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.promotionsTitle),
      body: Column(
        children: [
          PageTabs(
            labels: [for (final kind in OfferKind.values) kind.tab(l10n)],
            selectedIndex: _kind.index,
            onChanged: (index) => setState(() => _kind = OfferKind.values[index]),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey(_kind),
              list: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: ref.read(provider.notifier).refreshQuietly,
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              empty: AmansiEmptyState(
                icon: AmansiIcons.gift,
                title: _kind.emptyTitle(l10n),
                message: _kind.emptyMessage(l10n),
              ),
              builder: (offers) => [
                for (final offer in offers)
                  Padding(
                    key: ValueKey(offer.record.id),
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    child: OfferCard(
                      offer: offer,
                      onTap: () => _open(OfferDetailsScreen(offer: offer)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: canChange
          ? BottomActionBar(
              child: ActionButton(
                label: _kind.createAction(l10n),
                onPressed: () => _open(OfferFormScreen(kind: _kind)),
              ),
            )
          : null,
    );
  }
}
