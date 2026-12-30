import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationLabel extends StatelessWidget {
  const ApplicationLabel({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
      const SizedBox(height: AmansiSpacing.xs),
      child,
    ],
  );
}
