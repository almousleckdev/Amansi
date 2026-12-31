import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/offer_draft.dart';
import 'moment_field.dart';

class OfferDatesSection extends StatelessWidget {
  const OfferDatesSection({super.key, required this.draft});

  final OfferDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.offerDatesSection,
      children: [
        MomentField(label: l10n.offerStartLabel, moment: draft.start, onChanged: draft.changeStart),
        MomentField(
          label: l10n.offerEndLabel,
          moment: draft.end,
          onChanged: draft.changeEnd,
          error: draft.endsTooEarly ? l10n.offerEndsTooEarly : null,
        ),
      ],
    );
  }
}
