import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_fact.dart';

class AmansiFactTiles extends StatelessWidget {
  const AmansiFactTiles({super.key, required this.facts});

  final List<AmansiFact> facts;

  Widget _tile(AmansiFact fact) => Container(
    padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
    decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(fact.label, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
        const SizedBox(height: 2),
        Text(
          fact.value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
        ),
        if (fact.detail case final detail?)
          Text(detail, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AmansiSpacing.s,
      children: [for (final fact in facts) Expanded(child: _tile(fact))],
    ),
  );
}
