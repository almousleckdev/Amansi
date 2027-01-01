import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../people_words.dart';

class PeoplePicker extends StatelessWidget {
  const PeoplePicker({super.key, required this.people, required this.onChanged});

  static const _tileHeight = 64.0;

  final int people;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 4,
    shrinkWrap: true,
    primary: false,
    padding: EdgeInsets.zero,
    mainAxisSpacing: AmansiSpacing.s,
    crossAxisSpacing: AmansiSpacing.s,
    children: [for (var count = 1; count <= mostPeopleCounted; count++) _tile(context, count)],
  );

  Widget _tile(BuildContext context, int count) {
    final selected = count == people;
    return Semantics(
      button: true,
      selected: selected,
      label: peopleWords(AppLocalizations.of(context), count),
      excludeSemantics: true,
      onTap: () => onChanged(count),
      child: AmansiTappable(
        onTap: () => onChanged(count),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: _tileHeight),
          padding: const EdgeInsets.all(AmansiSpacing.s),
          decoration: BoxDecoration(
            color: selected ? AmansiColors.accent : AmansiColors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: FittedBox(
            child: Text(
              count == mostPeopleCounted ? '$count+' : '$count',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
