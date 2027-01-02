import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../extra_offer_draft.dart';

class ExtraOfferCard extends StatelessWidget {
  const ExtraOfferCard({super.key, required this.extra, required this.onDaysChanged, required this.onRemove});

  final ExtraOfferDraft extra;
  final ValueChanged<int> onDaysChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const gap = SizedBox(height: AmansiSpacing.s);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmansiTextField(
            label: l10n.extraNameLabel,
            hintText: l10n.extraNameHint,
            controller: extra.name,
            maxLength: ExtraOffer.longestName,
          ),
          gap,
          AmansiTextField(
            label: l10n.extraPriceLabel,
            hintText: l10n.extraPriceHint,
            controller: extra.price,
            keyboardType: TextInputType.number,
            inputFormatters: wholeAmountFormatters,
          ),
          gap,
          SeatStepperRow(
            icon: AmansiIcons.calendar,
            label: l10n.extraDaysAheadLabel,
            count: extra.daysAhead,
            least: 0,
            most: ExtraOffer.mostDaysAhead,
            onChanged: onDaysChanged,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AmansiTextButton(label: l10n.removeExtraAction, color: AmansiColors.danger, onPressed: onRemove),
          ),
        ],
      ),
    );
  }
}
