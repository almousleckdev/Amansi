import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/two_columns.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/promotion.dart';
import '../drafts/promotion_draft.dart';
import '../occasion_idea.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/promotion_step_scaffold.dart';
import '../words/occasion_words.dart';
import 'promotion_dishes_screen.dart';

class PromotionOccasionScreen extends ConsumerStatefulWidget {
  const PromotionOccasionScreen({super.key, this.promotion}) : again = false;

  const PromotionOccasionScreen.again({super.key, required Promotion this.promotion}) : again = true;

  final Promotion? promotion;
  final bool again;

  @override
  ConsumerState<PromotionOccasionScreen> createState() => _PromotionOccasionScreenState();
}

class _PromotionOccasionScreenState extends ConsumerState<PromotionOccasionScreen> {
  late final PromotionDraft _draft = _createDraft(ref.read(clockProvider)());
  late OccasionIdea? _idea = OccasionIdea.of(_draft.occasion);

  PromotionDraft _createDraft(DateTime now) {
    final details = widget.promotion?.details;
    return PromotionDraft(now: now, details: widget.again ? details?.repeatedFrom(now) : details);
  }

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _choose(OccasionIdea idea) {
    setState(() => _idea = idea);
    _draft.chooseOccasion(idea.occasion, proposedName: idea.proposedName(AppLocalizations.of(context)));
  }

  Future<void> _continue() async {
    final navigator = Navigator.of(context);
    final saved = await navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => PromotionDishesScreen(draft: _draft, promotion: widget.again ? null : widget.promotion),
      ),
    );
    if (saved == true && mounted) navigator.pop(true);
  }

  List<Widget> _group(String title, List<OccasionIdea> ideas) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    ),
    TwoColumns(
      children: [
        for (final idea in ideas) OccasionTile(idea: idea, selected: idea == _idea, onTap: () => _choose(idea)),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) => UnsavedChangesGuard(
        hasChanges: _draft.hasChanges,
        saving: false,
        child: PromotionStepScaffold(
          step: 1,
          title: widget.again ? l10n.newOfferAction : widget.promotion?.title ?? l10n.newOfferAction,
          actionLabel: l10n.continueAction,
          onAction: _idea == null ? null : _continue,
          children: [
            Text(l10n.occasionQuestion, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ..._group(l10n.occasionRestaurantGroup, const [
              OccasionIdea.opening,
              OccasionIdea.newDish,
              OccasionIdea.newAddress,
              OccasionIdea.anniversary,
            ]),
            ..._group(l10n.occasionFeastGroup, const [
              OccasionIdea.newYear,
              OccasionIdea.ramadan,
              OccasionIdea.tabaski,
              OccasionIdea.independence,
              OccasionIdea.otherFeast,
            ]),
            ..._group(l10n.occasionMomentGroup, const [
              OccasionIdea.quietHours,
              OccasionIdea.matchNight,
              OccasionIdea.festival,
              OccasionIdea.other,
            ]),
          ],
        ),
      ),
    );
  }
}
