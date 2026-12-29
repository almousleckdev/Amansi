import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'address_choice_surface.dart';

class CurrentPositionTile extends StatelessWidget {
  const CurrentPositionTile({super.key, required this.inUse, required this.onTap});

  final bool inUse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AddressChoiceSurface(
    inUse: inUse,
    onTap: onTap,
    child: Row(
      children: [
        const AmansiIcon(AmansiIcons.myLocation, color: AmansiColors.primary, size: 22),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(
            AppLocalizations.of(context).currentPositionLabel,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
          ),
        ),
        if (inUse) const AmansiIcon(AmansiIcons.done, color: AmansiColors.primary, size: 22),
        const SizedBox(width: AmansiSpacing.s),
      ],
    ),
  );
}
