import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';

class ActiveDeliveryHeader extends StatelessWidget {
  const ActiveDeliveryHeader({super.key, required this.orderReference, required this.onBack});

  final String orderReference;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AmansiColors.primary,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.xs, AmansiSpacing.xs, AmansiSpacing.m, AmansiSpacing.l),
            child: Row(
              children: [
                AmansiBackButton(iconColor: AmansiColors.surface, onPressed: onBack),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.activeDeliveryTitle,
                        style: const TextStyle(color: AmansiColors.surface, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        l10n.activeDeliveryReference(orderReference),
                        style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs + 2),
                  decoration: BoxDecoration(color: AmansiColors.success, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    l10n.deliveryInProgressStatus,
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
