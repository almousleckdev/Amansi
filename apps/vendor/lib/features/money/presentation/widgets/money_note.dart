import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class MoneyNote extends StatelessWidget {
  const MoneyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: AmansiColors.textMuted));
}
