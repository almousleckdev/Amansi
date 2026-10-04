import '../../../l10n/generated/app_localizations.dart';
import '../data/restaurant_menu_dto.dart';

String optionGroupRule(AppLocalizations l10n, OptionGroupDto group) {
  if (group.isSingleChoice) return l10n.chooseOneLabel;
  if (group.minSelections == group.maxSelections) return l10n.chooseExactlyLabel(group.maxSelections);
  if (group.minSelections > 0) return l10n.chooseBetweenLabel(group.minSelections, group.maxSelections);
  return l10n.chooseUpToLabel(group.maxSelections);
}
