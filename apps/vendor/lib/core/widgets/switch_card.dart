import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'muted_note.dart';

class SwitchCard extends StatelessWidget {
  const SwitchCard({super.key, required this.label, required this.note, required this.value, required this.onChanged});

  final String label;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              MutedNote(note),
            ],
          ),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Semantics(
          label: label,
          child: AmansiSwitch(value: value, onChanged: onChanged),
        ),
      ],
    ),
  );
}
