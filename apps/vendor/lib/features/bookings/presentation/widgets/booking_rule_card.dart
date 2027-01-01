import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/chip_choice.dart';
import '../../../../core/widgets/muted_note.dart';

class BookingRuleCard extends StatelessWidget {
  const BookingRuleCard({
    super.key,
    required this.question,
    required this.choices,
    required this.value,
    required this.describe,
    required this.example,
    required this.onChanged,
  });

  final String question;
  final List<int> choices;
  final int value;
  final String Function(int choice) describe;
  final String example;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    title: question,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AmansiSpacing.s,
      children: [
        ChipChoice<int>(
          choices: {...choices, value}.toList()..sort(),
          describe: describe,
          isSelected: (choice) => choice == value,
          onSelected: onChanged,
          backgroundColor: AmansiColors.surfaceMuted,
        ),
        MutedNote(example),
      ],
    ),
  );
}
