import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer.dart';
import '../words/offer_words.dart';
import 'offer_results.dart';
import 'offer_status_pill.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer, required this.onTap, this.onRepeat});

  final Offer offer;
  final VoidCallback onTap;
  final VoidCallback? onRepeat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiTappable(
      onTap: onTap,
      child: AmansiSectionCard(
        title: offer.title,
        subtitle: offer.summary(context),
        trailing: OfferStatusPill(offer: offer),
        child: Column(
          children: [
            AmansiFactRow(label: l10n.offerDatesFact, value: offer.dates(l10n)),
            OfferResults(record: offer.record),
            if (onRepeat != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmansiTextButton(label: l10n.repeatOfferAction, onPressed: onRepeat),
              ),
          ],
        ),
      ),
    );
  }
}
