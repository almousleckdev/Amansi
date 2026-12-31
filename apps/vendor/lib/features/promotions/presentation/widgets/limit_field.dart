import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/offer_draft.dart';

class LimitField extends StatelessWidget {
  const LimitField({super.key, required this.label, required this.field, this.hint, this.unit});

  final String label;
  final TextEditingController field;
  final String? hint;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationLabel(
      label: label,
      child: ApplicationTextField(
        controller: field,
        hint: hint ?? l10n.noLimit,
        keyboardType: TextInputType.number,
        inputFormatters: wholeAmountFormatters,
        unit: unit,
        error: OfferDraft.isZero(field) ? l10n.amountAboveZero : null,
      ),
    );
  }
}
