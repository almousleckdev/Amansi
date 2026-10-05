import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OfferAddressRow extends StatelessWidget {
  const OfferAddressRow({super.key, required this.icon, required this.text});

  final AmansiIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AmansiIcon(icon, size: 18, color: AmansiColors.primary),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
          ),
        ),
      ],
    );
  }
}
