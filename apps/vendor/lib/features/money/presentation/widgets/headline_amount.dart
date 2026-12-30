import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

class HeadlineAmount extends StatelessWidget {
  const HeadlineAmount({super.key, required this.label, required this.amount});

  final String label;
  final MoneyDto amount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          amount.format(Localizations.localeOf(context).languageCode),
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: AmansiColors.primary),
        ),
      ),
    ],
  );
}
