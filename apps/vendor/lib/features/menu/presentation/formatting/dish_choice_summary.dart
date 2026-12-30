import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish_choice.dart';

String dishChoiceSummary(AppLocalizations l10n, DishChoice choice) =>
    l10n.choiceSummary(_rule(l10n, choice), choice.options.map((option) => option.name).join(', '));

String _rule(AppLocalizations l10n, DishChoice choice) {
  if (!choice.allowsSeveral) return choice.required ? l10n.choiceRuleOneRequired : l10n.choiceRuleOneOptional;
  if (choice.minimum == 0) return l10n.choiceRuleUpTo(choice.maximum);
  if (choice.minimum == choice.maximum) return l10n.choiceRuleExactly(choice.maximum);
  return l10n.choiceRuleBetween(choice.minimum, choice.maximum);
}
