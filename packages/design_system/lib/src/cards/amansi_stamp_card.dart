import 'package:flutter/widgets.dart';

import '../adaptive/amansi_check_mark.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_section_card.dart';

class AmansiStampCard extends StatelessWidget {
  const AmansiStampCard({
    super.key,
    required this.title,
    required this.countLabel,
    required this.stamps,
    required this.stampsNeeded,
    this.goal,
    this.conditions,
  });

  final String title;
  final String countLabel;
  final int stamps;
  final int stampsNeeded;
  final String? goal;
  final String? conditions;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    title: title,
    trailing: Text(countLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (var stamp = 0; stamp < stampsNeeded; stamp++) AmansiCheckMark(selected: stamp < stamps)],
          ),
        ),
        if (goal case final goal?)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.m),
            child: Text(goal, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        if (conditions case final conditions?)
          Text(conditions, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
      ],
    ),
  );
}
