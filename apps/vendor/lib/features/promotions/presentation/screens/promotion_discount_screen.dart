import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_action.dart';
import '../../data/offer_kind.dart';
import '../../data/offer_status.dart';
import '../../data/promotion.dart';
import '../drafts/promotion_draft.dart';
import '../providers/offer_list_providers.dart';
import '../providers/promotion_preview_provider.dart';
import '../widgets/discount_section.dart';
import '../widgets/offer_dates_section.dart';
import '../widgets/offer_limits_section.dart';
import '../widgets/promotion_hours_section.dart';
import '../widgets/promotion_preview_card.dart';
import '../widgets/promotion_section.dart';
import '../widgets/promotion_step_scaffold.dart';

class PromotionDiscountScreen extends ConsumerStatefulWidget {
  const PromotionDiscountScreen({super.key, required this.draft, this.promotion});

  final PromotionDraft draft;
  final Promotion? promotion;

  @override
  ConsumerState<PromotionDiscountScreen> createState() => _PromotionDiscountScreenState();
}

class _PromotionDiscountScreenState extends ConsumerState<PromotionDiscountScreen> with ApiActionRunner {
  late String? _id = widget.promotion?.record.id;

  PromotionDraft get _draft => widget.draft;

  bool get _heldByNaddina => widget.promotion?.record.pausedByPlatform ?? false;

  @override
  void initState() {
    super.initState();
    _draft.addListener(_showPreview);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPreview());
  }

  @override
  void dispose() {
    _draft.removeListener(_showPreview);
    super.dispose();
  }

  void _showPreview() {
    if (mounted) ref.read(promotionPreviewProvider.notifier).show(_draft.isComplete ? _draft.details : null);
  }

  Future<void> _save() async {
    final offers = ref.read(offerListProviders[OfferKind.promotion]!.notifier);
    final action = widget.promotion?.record.status == OfferStatus.paused ? OfferAction.resume : OfferAction.submit;
    final done = await run(() async {
      final id = _id = await offers.save(_draft.details, id: _id);
      if (!_heldByNaddina) await offers.act(id, action);
    });
    if (!done || !mounted) return;
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      _heldByNaddina
          ? l10n.offerChangesSavedMessage
          : _draft.start.isAfter(ref.read(clockProvider)())
          ? l10n.offerScheduledMessage
          : l10n.offerOnlineMessage,
      tone: AmansiMessageTone.success,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canBePublished = ref.watch(promotionPreviewProvider).valueOrNull?.canBePublished ?? true;
    return PopScope(
      canPop: !busy,
      child: ListenableBuilder(
        listenable: _draft,
        builder: (context, _) => PromotionStepScaffold(
          step: 3,
          title: l10n.discountTitle,
          busy: busy,
          actionLabel: _heldByNaddina ? l10n.saveAction : l10n.publishAction,
          onAction: _draft.isComplete && (canBePublished || _heldByNaddina) ? _save : null,
          children: [
            DiscountSection(draft: _draft),
            PromotionPreviewCard(kind: _draft.kind),
            PromotionSection(draft: _draft),
            OfferDatesSection(draft: _draft),
            PromotionHoursSection(draft: _draft),
            OfferLimitsSection(draft: _draft, startsOpen: false),
            MutedNote(_heldByNaddina ? l10n.offerPausedByNaddina(OfferKind.promotion.name) : l10n.publishedAtOnceNote),
          ],
        ),
      ),
    );
  }
}
