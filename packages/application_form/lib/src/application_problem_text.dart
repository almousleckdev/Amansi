import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ApplicationProblemText extends StatelessWidget {
  const ApplicationProblemText({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AmansiSpacing.xs, left: AmansiSpacing.m),
    child: Text(message, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
  );
}
