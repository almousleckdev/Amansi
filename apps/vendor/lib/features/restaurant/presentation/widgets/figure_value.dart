import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class FigureValue extends StatelessWidget {
  const FigureValue({
    super.key,
    required this.value,
    required this.caption,
    this.valueColor = AmansiColors.surface,
    this.captionColor = AmansiColors.surface,
  });

  final String? value;
  final String caption;
  final Color valueColor;
  final Color captionColor;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value ?? '–',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: valueColor),
        ),
        Text(caption, style: TextStyle(fontSize: 13, color: captionColor)),
      ],
    ),
  );
}
