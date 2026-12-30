import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class DeliveryCompletedContent extends StatelessWidget {
  const DeliveryCompletedContent({super.key, required this.earning});

  final MoneyDto earning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AmansiIconBadge(icon: AmansiIcons.done, size: 64, color: AmansiColors.success),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            l10n.deliveryCompletedTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.deliveryCompletedMessage(earning.formatWithCode(localeName)),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
          const SizedBox(height: AmansiSpacing.l),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.okAction, onPressed: () => Navigator.of(context).pop()),
          ),
        ],
      ),
    );
  }
}
