import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';

class SalesChange extends StatelessWidget {
  const SalesChange({super.key, required this.current, required this.previous});

  final MoneyDto current;
  final MoneyDto previous;

  @override
  Widget build(BuildContext context) {
    if (previous.amountMinorUnits <= 0) return const SizedBox.shrink();
    final share = (current.amountMinorUnits - previous.amountMinorUnits) / previous.amountMinorUnits;
    final percent = NumberFormat.percentPattern(Localizations.localeOf(context).languageCode).format(share.abs());
    final (sign, color) = switch (share) {
      > 0 => ('+', AmansiColors.messageSuccess),
      < 0 => ('−', AmansiColors.danger),
      _ => ('', AmansiColors.textMuted),
    };
    return Text(
      AppLocalizations.of(context).changeSincePrevious('$sign$percent'),
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
    );
  }
}
