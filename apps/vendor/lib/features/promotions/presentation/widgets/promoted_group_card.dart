import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/data/dish.dart';
import '../../../menu/data/menu_section.dart';
import 'promoted_dish_row.dart';

class PromotedGroupCard extends StatefulWidget {
  const PromotedGroupCard({
    super.key,
    required this.group,
    required this.dishes,
    required this.chosen,
    required this.onToggleGroup,
    required this.onToggleDish,
  });

  final MenuSection group;
  final List<Dish> dishes;
  final Set<String> chosen;
  final VoidCallback onToggleGroup;
  final ValueChanged<String> onToggleDish;

  @override
  State<PromotedGroupCard> createState() => _PromotedGroupCardState();
}

class _PromotedGroupCardState extends State<PromotedGroupCard> {
  bool _open = false;

  String _summary(AppLocalizations l10n, int chosen, int total) {
    if (chosen == 0 || total == 0) return l10n.dishCount(total);
    return chosen == total ? l10n.allDishesChosen(total) : l10n.someDishesChosen(chosen, total);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dishes = widget.dishes;
    final chosen = dishes.where((dish) => widget.chosen.contains(dish.id)).length;
    return AmansiSectionCard(
      child: Column(
        children: [
          Row(
            spacing: AmansiSpacing.s,
            children: [
              Expanded(
                child: AmansiTappable(
                  onTap: dishes.isEmpty ? null : widget.onToggleGroup,
                  child: Row(
                    spacing: AmansiSpacing.s,
                    children: [
                      AmansiCheckMark(
                        selected: dishes.isNotEmpty && chosen == dishes.length,
                        partly: chosen > 0 && chosen < dishes.length,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.group.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            Text(
                              _summary(l10n, chosen, dishes.length),
                              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (dishes.isNotEmpty)
                AmansiIconButton(
                  icon: _open ? AmansiIcons.chevronUp : AmansiIcons.chevronDown,
                  tooltip: l10n.showDishesAction(widget.group.name),
                  onPressed: () => setState(() => _open = !_open),
                ),
            ],
          ),
          if (_open)
            for (final dish in dishes)
              Padding(
                padding: const EdgeInsets.only(top: AmansiSpacing.m),
                child: PromotedDishRow(
                  dish: dish,
                  selected: widget.chosen.contains(dish.id),
                  onTap: () => widget.onToggleDish(dish.id),
                ),
              ),
        ],
      ),
    );
  }
}
