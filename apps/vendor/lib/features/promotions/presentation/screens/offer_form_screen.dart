import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/coupon.dart';
import '../../data/offer_kind.dart';
import '../drafts/campaign_draft.dart';
import '../drafts/coupon_draft.dart';
import '../drafts/discount_draft.dart';
import '../drafts/offer_draft.dart';
import '../providers/offer_list_providers.dart';
import '../widgets/campaign_section.dart';
import '../widgets/coupon_section.dart';
import '../widgets/discount_section.dart';
import '../widgets/offer_dates_section.dart';
import '../widgets/offer_limits_section.dart';
import '../words/offer_kind_words.dart';

class OfferFormScreen extends ConsumerStatefulWidget {
  const OfferFormScreen.coupon({super.key, this.coupon}) : kind = OfferKind.coupon;

  const OfferFormScreen.campaign({super.key}) : kind = OfferKind.campaign, coupon = null;

  final OfferKind kind;
  final Coupon? coupon;

  @override
  ConsumerState<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends ConsumerState<OfferFormScreen> with ApiActionRunner {
  late final OfferDraft _draft = _createDraft(ref.read(clockProvider)());

  OfferDraft _createDraft(DateTime now) =>
      widget.kind == OfferKind.campaign ? CampaignDraft(now: now) : CouponDraft(now: now, coupon: widget.coupon);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final list = ref.read(offerListProviders[widget.kind]!.notifier);
    final id = widget.coupon?.record.id;
    final saved = await run(() => list.save(_draft.details, id: id));
    if (!saved || !mounted) return;
    final l10n = AppLocalizations.of(context);
    showAmansiMessage(
      context,
      id == null ? widget.kind.createdMessage(l10n) : l10n.offerChangesSavedMessage,
      tone: AmansiMessageTone.success,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = _draft;
    return SaveScaffold(
      title: widget.coupon?.title ?? widget.kind.createAction(l10n),
      draft: draft,
      saving: busy,
      onSave: _save,
      builder: (_) => [
        if (draft is CouponDraft) CouponSection(draft: draft),
        if (draft is CampaignDraft) CampaignSection(draft: draft),
        if (draft is DiscountDraft) DiscountSection(draft: draft),
        OfferDatesSection(draft: draft),
        if (draft is DiscountDraft) OfferLimitsSection(draft: draft),
      ],
    );
  }
}
