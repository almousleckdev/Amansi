import 'package:flutter/widgets.dart';

import '../../../../core/widgets/page_tabs.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/period_choice.dart';
import '../period_words.dart';

class PeriodTabs extends StatelessWidget {
  const PeriodTabs({super.key, required this.selected, required this.onChanged});

  final PeriodChoice selected;
  final ValueChanged<PeriodChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PageTabs(
      labels: [for (final choice in PeriodChoice.values) choice.label(l10n)],
      selectedIndex: selected.index,
      onChanged: (index) => onChanged(PeriodChoice.values[index]),
    );
  }
}
