import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class FigureValue extends StatelessWidget {
  const FigureValue({super.key, required this.value, required this.caption});

  final String? value;
  final String caption;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value ?? '–',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AmansiColors.surface),
        ),
        Text(caption, style: const TextStyle(fontSize: 13, color: AmansiColors.surface)),
      ],
    ),
  );
}
