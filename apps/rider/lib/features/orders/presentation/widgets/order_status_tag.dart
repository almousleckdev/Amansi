import 'package:flutter/material.dart';

import 'order_tag_tone.dart';

class OrderStatusTag extends StatelessWidget {
  const OrderStatusTag({super.key, required this.label, required this.tone});

  final String label;
  final OrderTagTone tone;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
