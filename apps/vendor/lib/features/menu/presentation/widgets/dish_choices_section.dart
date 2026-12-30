import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import '../../data/dish_choice.dart';
import '../formatting/dish_choice_summary.dart';
import '../screens/choice_screen.dart';

class DishChoicesSection extends StatelessWidget {
  const DishChoicesSection({super.key, required this.dish});

  final Dish? dish;

  void _open(BuildContext context, Dish dish, DishChoice? choice) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChoiceScreen(dish: dish, choice: choice),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = dish;
    return ApplicationSection(
      title: l10n.dishChoicesTitle,
      children: [
        Text(
          saved == null ? l10n.dishChoicesAfterSaving : l10n.dishChoicesMessage,
          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        ),
        if (saved != null) ...[
          for (final choice in saved.choices)
            ClipRRect(
              key: ValueKey(choice.id),
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: AmansiColors.surface,
                child: AmansiListTile(
                  title: Text(choice.name),
                  subtitle: Text(dishChoiceSummary(l10n, choice), maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted),
                  onTap: () => _open(context, saved, choice),
                ),
              ),
            ),
          AmansiButton(
            label: l10n.addChoiceAction,
            secondary: true,
            pill: true,
            foregroundColor: AmansiColors.primary,
            onPressed: () => _open(context, saved, null),
          ),
        ],
      ],
    );
  }
}
