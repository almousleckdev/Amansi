import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_switch.dart';

class AmansiSwitchRow extends StatelessWidget {
  const AmansiSwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(subtitle, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
          ],
        ),
      ),
      const SizedBox(width: AmansiSpacing.s),
      Semantics(
        label: title,
        child: AmansiSwitch(value: value, onChanged: onChanged),
      ),
    ],
  );
}
