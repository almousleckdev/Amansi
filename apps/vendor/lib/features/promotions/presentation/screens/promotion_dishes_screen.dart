import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../core/widgets/page_tabs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/data/restaurant_menu.dart';
import '../../../menu/presentation/providers/menu_provider.dart';
import '../../data/promotion.dart';
import '../../data/selection_kind.dart';
import '../drafts/promoted_dishes.dart';
import '../drafts/promotion_draft.dart';
import '../widgets/promoted_dish_row.dart';
import '../widgets/promoted_group_card.dart';
import '../widgets/promotion_step_scaffold.dart';
import 'promotion_discount_screen.dart';

class PromotionDishesScreen extends ConsumerStatefulWidget {
  const PromotionDishesScreen({super.key, required this.draft, this.promotion});

  final PromotionDraft draft;
  final Promotion? promotion;

  @override
  ConsumerState<PromotionDishesScreen> createState() => _PromotionDishesScreenState();
}

class _PromotionDishesScreenState extends ConsumerState<PromotionDishesScreen> {
  late SelectionKind _tab = widget.draft.selection.kind;

  PromotionDraft get _draft => widget.draft;

  void _openTab(SelectionKind tab, RestaurantMenu menu) {
    setState(() => _tab = tab);
    if (tab == SelectionKind.menu) {
      _draft.chooseWholeMenu();
    } else {
      _draft.chooseDishes(_draft.promoted, menu);
    }
  }

  void _change(RestaurantMenu menu, PromotedDishes Function(PromotedDishes current) change) =>
      _draft.chooseDishes(change(_draft.promoted), menu);

  Future<void> _continue() async {
    final navigator = Navigator.of(context);
    final saved = await navigator.push(
      MaterialPageRoute<bool>(
        builder: (_) => PromotionDiscountScreen(draft: _draft, promotion: widget.promotion),
      ),
    );
    if (saved == true && mounted) navigator.pop(true);
  }

  List<Widget> _choices(AppLocalizations l10n, RestaurantMenu menu) {
    final chosen = _draft.promoted.idsIn(menu);
    return switch (_tab) {
      SelectionKind.menu => [MutedNote(l10n.wholeMenuNote(l10n.dishCount(menu.dishes.length)))],
      SelectionKind.groups when menu.sections.isEmpty => [MutedNote(l10n.noGroupsNote)],
      SelectionKind.groups => [
        for (final group in menu.sections)
          Padding(
            key: ValueKey(group.id),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: PromotedGroupCard(
              group: group,
              dishes: [
                for (final dish in menu.dishes)
                  if (group.dishIds.contains(dish.id)) dish,
              ],
              chosen: chosen,
              onToggleGroup: () => _change(menu, (current) => current.toggleGroup(group, menu)),
              onToggleDish: (id) => _change(menu, (current) => current.toggleDish(id, menu)),
            ),
          ),
      ],
      SelectionKind.dishes => [
        for (final dish in menu.dishes)
          Padding(
            key: ValueKey(dish.id),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: AmansiSectionCard(
              child: PromotedDishRow(
                dish: dish,
                selected: chosen.contains(dish.id),
                onTap: () => _change(menu, (current) => current.toggleDish(dish.id, menu)),
              ),
            ),
          ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answer = ref.watch(menuProvider);
    final menu = answer.valueOrNull;
    return ListenableBuilder(
      listenable: _draft,
      builder: (context, _) {
        final selection = _draft.selection;
        final count = menu == null || selection.isWholeMenu ? null : _draft.promoted.idsIn(menu).length;
        return PromotionStepScaffold(
          step: 2,
          title: l10n.promotedDishesTitle,
          actionLabel: count == null || count == 0
              ? l10n.continueAction
              : l10n.continueWithDishes(l10n.dishCount(count)),
          onAction: menu == null || menu.dishes.isEmpty || count == 0 ? null : _continue,
          header: menu == null
              ? null
              : PageTabs(
                  labels: [l10n.wholeMenuChoice, l10n.groupsTab, l10n.dishesTab],
                  selectedIndex: _tab.index,
                  onChanged: (index) => _openTab(SelectionKind.values[index], menu),
                ),
          children: menu == null
              ? [
                  if (answer.hasError && !answer.isLoading)
                    ApiErrorRetry(error: answer.error!, onRetry: () => ref.invalidate(menuProvider))
                  else
                    const Center(child: ShimmerCircle(diameter: 24)),
                ]
              : _choices(l10n, menu),
        );
      },
    );
  }
}
