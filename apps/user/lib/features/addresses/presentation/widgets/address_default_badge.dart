import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';

class AddressDefaultBadge extends StatelessWidget {
  const AddressDefaultBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(4)),
    child: Text(
      AppLocalizations.of(context).defaultAddressBadge,
      style: const TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w600, fontSize: 12),
    ),
  );
}
