import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../ordering_status_look.dart';

class OrderingStatusText extends StatelessWidget {
  const OrderingStatusText({super.key, required this.look});

  final OrderingStatusLook look;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AmansiIcon(look.icon, color: look.color, size: 26),
      const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              look.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
            ),
            Text(look.message, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          ],
        ),
      ),
    ],
  );
}
