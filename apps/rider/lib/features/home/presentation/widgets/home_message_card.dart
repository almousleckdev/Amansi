import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class HomeMessageCard extends StatelessWidget {
  const HomeMessageCard({super.key, required this.icon, required this.title, required this.message, this.action});

  final AmansiIconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.l),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        children: [
          AmansiIconBadge(icon: icon, size: 56),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
          ),
          if (action != null) ...[const SizedBox(height: AmansiSpacing.m), action!],
        ],
      ),
    );
  }
}
