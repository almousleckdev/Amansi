import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/save_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/data/dish.dart';
import '../../data/loyalty_overview.dart';
import '../loyalty_draft.dart';
import '../providers/loyalty_provider.dart';
import 'loyalty_rules_card.dart';

class LoyaltyForm extends ConsumerStatefulWidget {
  const LoyaltyForm({super.key, required this.overview, required this.dishes});

  final LoyaltyOverview overview;
  final List<Dish> dishes;

  @override
  ConsumerState<LoyaltyForm> createState() => _LoyaltyFormState();
}

class _LoyaltyFormState extends ConsumerState<LoyaltyForm> with ApiActionRunner {
  late final _draft = LoyaltyDraft(widget.overview.programme);

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await run(() => ref.read(loyaltyRepositoryProvider).save(_draft.change));
    if (!saved || !mounted) return;
    _draft.markSaved();
    ref.invalidate(loyaltyProvider);
    showAmansiMessage(context, AppLocalizations.of(context).cardSavedMessage, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AmansiSpacing.m);
    return SaveScaffold(
      title: l10n.loyaltyTitle,
      draft: _draft,
      saving: busy,
      onSave: _save,
      builder: (_) => [
        AmansiSectionCard(
          title: l10n.yourCardTitle,
          child: AmansiSwitchRow(
            title: l10n.cardActiveLabel,
            subtitle: l10n.cardActiveHint,
            value: _draft.active,
            onChanged: (active) => _draft.switchActive(active: active),
          ),
        ),
        gap,
        LoyaltyRulesCard(draft: _draft, saved: widget.overview.programme, dishes: widget.dishes),
        gap,
        AmansiNote(icon: AmansiIcons.info, message: l10n.giftCostNote),
        gap,
        AmansiSectionCard(
          child: AmansiFactTiles(
            facts: [
              AmansiFact(label: l10n.openCardsLabel, value: '${widget.overview.openCards}'),
              AmansiFact(label: l10n.giftsGivenLabel, value: '${widget.overview.giftsGiven}'),
            ],
          ),
        ),
        if (widget.overview.openCards > 0) ...[gap, MutedNote(l10n.startedCardsNote)],
      ],
    );
  }
}
