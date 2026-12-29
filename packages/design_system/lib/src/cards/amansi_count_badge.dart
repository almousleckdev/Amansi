import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';

class AmansiCountBadge extends StatelessWidget {
  const AmansiCountBadge({super.key, required this.count, this.color = AmansiColors.danger});

  static const _highest = 99;

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
      child: Text(
        count > _highest ? '$_highest+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AmansiColors.surface, fontSize: 10.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
