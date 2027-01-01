import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';

class AmansiCouponAmount extends StatelessWidget {
  const AmansiCouponAmount({super.key, required this.value, this.unit, this.color = AmansiColors.accent});

  final String value;
  final String? unit;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(color: color, fontSize: 24, height: 1.1, fontWeight: FontWeight.w700),
        ),
        if (unit case final unit?)
          Text(
            unit,
            style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
      ],
    ),
  );
}
