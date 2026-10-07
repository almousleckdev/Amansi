import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/order_line_dto.dart';
import 'order_line_image.dart';

class OrderItemThumbnails extends StatelessWidget {
  const OrderItemThumbnails({super.key, required this.lines, this.size = 38, this.maxVisible = 4});

  final List<OrderLineDto> lines;
  final double size;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final visible = lines.take(maxVisible).toList();
    final hidden = lines.length - visible.length;
    return Row(
      children: [
        for (final line in visible)
          Padding(
            padding: const EdgeInsets.only(right: AmansiSpacing.xs + 2),
            child: OrderLineImage(url: line.imageUrl, size: size),
          ),
        if (hidden > 0)
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(10)),
            child: Text(
              '+$hidden',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AmansiColors.textMuted),
            ),
          ),
      ],
    );
  }
}
