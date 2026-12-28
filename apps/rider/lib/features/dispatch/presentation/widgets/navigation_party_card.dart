import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';

class NavigationPartyCard extends StatelessWidget {
  const NavigationPartyCard({super.key, required this.delivery, required this.onCall});

  final DeliveryDto delivery;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final toCustomer = delivery.status.headsToCustomer;
    final leg = delivery.remaining ?? delivery.delivery;
    final MoneyDto earning = delivery.driverEarning;
    return Container(
      decoration: const BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 18, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AmansiIconBadge(icon: toCustomer ? AmansiIcons.profile : AmansiIcons.restaurant, size: 56),
                  const SizedBox(width: AmansiSpacing.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          toCustomer ? l10n.clientLabel : l10n.restaurantLabel,
                          style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
                        ),
                        Text(
                          toCustomer
                              ? delivery.dropoff.recipientName ?? delivery.dropoff.landmark
                              : delivery.pickup.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AmansiColors.primary,
                          ),
                        ),
                        Text(
                          l10n.distanceAndMinutes(formatKilometers(leg.kilometers, localeName), leg.minutes),
                          style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  AmansiCircleButton(
                    icon: AmansiIcons.phone,
                    tooltip: l10n.callAction,
                    backgroundColor: AmansiColors.surface,
                    iconColor: AmansiColors.primary,
                    diameter: 48,
                    onPressed: onCall,
                  ),
                ],
              ),
              const SizedBox(height: AmansiSpacing.m),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AmansiSpacing.m),
                decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderDetailsTitle,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      l10n.activeDeliveryReference(delivery.orderReference),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      '${l10n.itemsCount(delivery.itemCount)} · ${earning.format(localeName)}',
                      style: const TextStyle(color: AmansiColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
