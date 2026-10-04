import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.ordersComingSoonTitle),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AmansiIcon(
                AmansiIcons.orders,
                size: 48,
                color: AmansiColors.textMuted,
              ),
              const SizedBox(height: AmansiSpacing.m),
              Text(l10n.ordersComingSoonMessage, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
