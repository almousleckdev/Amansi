import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/offer.dart';
import '../../data/offer_kind.dart';
import '../../data/offer_shelf.dart';
import '../../data/promotion.dart';
import '../offer_form_for.dart';
import '../providers/offer_list_providers.dart';
import '../widgets/offer_card.dart';
import '../widgets/running_promotion_card.dart';
import '../words/offer_kind_words.dart';
import '../words/offer_shelf_words.dart';
import 'offer_details_screen.dart';
import 'promotion_occasion_screen.dart';

class PromotionsScreen extends ConsumerStatefulWidget {
  const PromotionsScreen({super.key});

  @override
  ConsumerState<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends ConsumerState<PromotionsScreen> with ApiActionRunner {
  OfferKind _kind = OfferKind.promotion;

  Future<bool> _remove(Offer offer) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.removeOfferQuestion(offer.title),
      content: l10n.removeOfferMessage,
      confirmText: l10n.removeOfferAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    return confirmed && mounted && await run(() => ref.read(offerListProviders[offer.kind]!.notifier).remove(offer));
  }

  Widget _offer(Offer offer, {required bool removable}) {
    void openDetails() => _open(OfferDetailsScreen(offer: offer));
    if (offer is Promotion && offer.shelfAt(ref.read(clockProvider)()) == OfferShelf.running) {
      return RunningPromotionCard(promotion: offer, onTap: openDetails);
    }
    final card = OfferCard(
      offer: offer,
      onTap: openDetails,
      onRepeat: removable && offer is Promotion ? () => _open(PromotionOccasionScreen.again(promotion: offer)) : null,
    );
    if (!removable) return card;
    return AmansiSwipeToRemove(
      id: offer.record.id,
      label: AppLocalizations.of(context).removeOfferAction,
      onRemove: () => _remove(offer),
      child: card,
    );
  }

  List<Widget> _shelf(OfferShelf shelf, List<Offer> offers, {required bool canChange}) {
    if (offers.isEmpty) return const [];
    final l10n = AppLocalizations.of(context);
    final title = shelf.title(l10n);
    final removable = canChange && shelf == OfferShelf.over;
    return [
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
          child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      if (removable)
        Padding(
          padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
          child: MutedNote(l10n.removeOfferHint),
        ),
      for (final offer in offers)
        Padding(
          key: ValueKey(offer.record.id),
          padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
          child: _offer(offer, removable: removable),
        ),
    ];
  }

  void _open(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = offerListProviders[_kind]!;
    final canChange = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.promotionManage) ?? false),
    );
    final now = ref.watch(clockProvider)();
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
                for (final shelf in OfferShelf.values)
                  ..._shelf(shelf, [
                    for (final offer in offers)
                      if (offer.shelfAt(now) == shelf) offer,
                  ], canChange: canChange),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: canChange
          ? BottomActionBar(
              child: ActionButton(label: _kind.createAction(l10n), onPressed: () => _open(offerFormFor(_kind))),
            )
          : null,
    );
  }
}
