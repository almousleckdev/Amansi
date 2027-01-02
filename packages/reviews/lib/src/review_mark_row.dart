import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ReviewMarkRow extends StatelessWidget {
  const ReviewMarkRow({super.key, required this.label, required this.stars});

  final String label;
  final Widget stars;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
      const SizedBox(width: AmansiSpacing.s),
      stars,
    ],
  );
}
