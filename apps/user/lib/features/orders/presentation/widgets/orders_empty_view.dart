import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OrdersEmptyView extends StatelessWidget {
  const OrdersEmptyView({super.key, required this.title, this.message, this.actionLabel, this.onAction});

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final detail = message;
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AmansiIcon(AmansiIcons.orders, size: 48, color: AmansiColors.textMuted),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (detail != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
          ],
          if (label != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(label: label, onPressed: onAction, compact: true),
          ],
        ],
      ),
    );
  }
}
