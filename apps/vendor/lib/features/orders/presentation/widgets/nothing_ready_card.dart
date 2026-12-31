import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

class NothingReadyCard extends StatelessWidget {
  const NothingReadyCard({super.key, required this.inKitchen, required this.onOpenKitchen});

  final int inKitchen;
  final VoidCallback onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: AmansiMenuRow(
        icon: AmansiIcons.deliveries,
        title: l10n.readyEmptyTitle,
        subtitle: inKitchen == 0 ? l10n.readyEmptyMessage : l10n.stillInKitchen(inKitchen),
        onTap: inKitchen == 0 ? null : onOpenKitchen,
      ),
    );
  }
}
