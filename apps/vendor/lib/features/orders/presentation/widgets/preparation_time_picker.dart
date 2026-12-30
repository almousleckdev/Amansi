import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../preparation_time.dart';

class PreparationTimePicker extends StatelessWidget {
  const PreparationTimePicker({super.key, required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onChanged = this.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.preparationQuestion, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: AmansiSpacing.s),
        Wrap(
          spacing: AmansiSpacing.s,
          runSpacing: AmansiSpacing.s,
          children: [
            for (final choice in PreparationTime.choices)
              Semantics(
                selected: choice == minutes,
                child: AmansiChip(
                  label: l10n.minutesOption(choice),
                  selected: choice == minutes,
                  onPressed: onChanged == null ? null : () => onChanged(choice),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
