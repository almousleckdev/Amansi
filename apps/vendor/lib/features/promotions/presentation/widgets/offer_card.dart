import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer.dart';
import '../words/offer_words.dart';
import 'offer_results.dart';
import 'offer_status_pill.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer, required this.onTap});

  final Offer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiTappable(
      onTap: onTap,
      child: AmansiSectionCard(
        title: offer.title,
        subtitle: offer.summary(l10n),
        trailing: OfferStatusPill(offer: offer),
        child: Column(
          children: [
            AmansiFactRow(label: l10n.offerDatesFact, value: offer.dates(l10n)),
            OfferResults(record: offer.record),
          ],
        ),
      ),
    );
  }
}
