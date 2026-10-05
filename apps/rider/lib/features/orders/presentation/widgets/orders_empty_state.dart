import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OrdersEmptyState extends StatelessWidget {
  const OrdersEmptyState({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final hint = message;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AmansiIconBadge(icon: AmansiIcons.deliveries, size: 64),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AmansiColors.primary),
            ),
            if (hint != null) ...[
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AmansiColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
