import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/option_dto.dart';

class SizeSegmentLabel extends StatelessWidget {
  const SizeSegmentLabel({super.key, required this.option, required this.localeName});

  final OptionDto option;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasDelta = option.priceDelta.amountMinorUnits > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          option.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        if (hasDelta)
          Text(
            l10n.priceDeltaLabel(option.priceDelta.format(localeName)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AmansiColors.textMuted),
          ),
      ],
    );
  }
}
