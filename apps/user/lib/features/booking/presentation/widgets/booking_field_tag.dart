import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BookingFieldTag extends StatelessWidget {
  const BookingFieldTag({super.key, required this.isRequired});

  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Text(
      isRequired ? l10n.requiredLabel : l10n.optionalLabel,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isRequired ? AmansiColors.primary : AmansiColors.textMuted,
      ),
    );
  }
}
