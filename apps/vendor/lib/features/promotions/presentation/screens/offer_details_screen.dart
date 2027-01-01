import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../messages/presentation/open_support_chat.dart';
import '../../data/offer.dart';
import '../../data/offer_action.dart';
import '../../data/offer_status.dart';
import '../offer_form_for.dart';
import '../providers/offer_list_providers.dart';
import '../widgets/offer_facts.dart';
import '../widgets/offer_results.dart';
import '../widgets/offer_status_pill.dart';
import '../words/offer_kind_words.dart';
import '../words/offer_words.dart';

class OfferDetailsScreen extends ConsumerStatefulWidget {
  const OfferDetailsScreen({super.key, required this.offer});

  final Offer offer;

  @override
  ConsumerState<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends ConsumerState<OfferDetailsScreen> with ApiActionRunner {
  Offer get _offer => widget.offer;

  Future<void> _act(OfferAction action) async {
    final l10n = AppLocalizations.of(context);
    late OfferStatus status;
    final done = await run(
      () async => status = await ref.read(offerListProviders[_offer.kind]!.notifier).act(_offer.record.id, action),
    );
    if (!done || !mounted) return;
    showAmansiMessage(context, _offer.doneMessage(status, l10n), tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  Future<void> _end() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.endOfferQuestion(_offer.title),
      content: l10n.endOfferMessage,
      confirmText: l10n.endOfferAction,
      cancelText: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed && mounted) await _act(OfferAction.end);
  }

  Future<void> _edit() async {
    final navigator = Navigator.of(context);
    final saved = await navigator.push(
      MaterialPageRoute<bool>(builder: (_) => offerFormFor(_offer.kind, offer: _offer)),
    );
    if (saved == true && mounted) navigator.pop();
  }

  List<Widget> _changes(AppLocalizations l10n) => [
    if (_offer.canEdit) AmansiMenuRow(icon: AmansiIcons.edit, title: l10n.editOfferAction, onTap: busy ? null : _edit),
    if (_offer.actions.contains(OfferAction.pause))
      AmansiMenuRow(
        icon: AmansiIcons.paused,
        title: _offer.actionLabel(OfferAction.pause, l10n),
        subtitle: _offer.pauseHint(l10n),
        onTap: busy ? null : () => _act(OfferAction.pause),
      ),
    if (_offer.actions.contains(OfferAction.end))
      AmansiMenuRow(
        icon: AmansiIcons.cancelled,
        title: _offer.actionLabel(OfferAction.end, l10n),
        destructive: true,
        onTap: busy ? null : _end,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final record = _offer.record;
    final canChange = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.promotionManage) ?? false),
    );
    final changes = canChange ? _changes(l10n) : const <Widget>[];
    final goLive = canChange
        ? _offer.actions.where((action) => action == OfferAction.submit || action == OfferAction.resume).firstOrNull
        : null;
    final sections = [
      if (record.status == OfferStatus.rejected)
        AmansiReasonCard(title: l10n.offerRejectedReasonTitle, reason: record.rejectionReason),
      if (record.pausedByPlatform)
        AmansiSectionCard(
          child: Column(
            children: [
              HighlightedNote(note: l10n.offerPausedByNaddina(_offer.kind.name)),
              if (record.pauseReason case final reason?) AmansiFactRow(label: l10n.pauseReasonFact, value: reason),
              AmansiMenuRow(
                icon: AmansiIcons.support,
                title: l10n.contactAction,
                onTap: () => unawaited(openSupportChat(context, ref)),
              ),
            ],
          ),
        ),
      AmansiSectionCard(
        title: _offer.title,
        subtitle: _offer.summary(context),
        trailing: OfferStatusPill(offer: _offer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_offer.description case final description?) MutedNote(description),
            OfferResults(record: record),
          ],
        ),
      ),
      AmansiSectionCard(child: OfferFacts(offer: _offer)),
      if (changes.isNotEmpty) AmansiSectionCard(child: Column(children: changes)),
    ];
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: _offer.kind.title(l10n)),
      body: ListView.separated(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AmansiSpacing.m),
        itemBuilder: (_, index) => sections[index],
      ),
      bottomNavigationBar: goLive == null
          ? null
          : BottomActionBar(
              child: ActionButton(
                label: _offer.actionLabel(goLive, l10n),
                loading: busy,
                onPressed: () => _act(goLive),
              ),
            ),
    );
  }
}
