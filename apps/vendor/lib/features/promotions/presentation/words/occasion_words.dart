import 'package:amansi_design_system/amansi_design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../occasion_idea.dart';

extension OccasionWords on OccasionIdea {
  AmansiIconData get icon => switch (this) {
    OccasionIdea.opening => AmansiIcons.storefront,
    OccasionIdea.newDish => AmansiIcons.restaurant,
    OccasionIdea.newAddress => AmansiIcons.locationOn,
    OccasionIdea.anniversary => AmansiIcons.gift,
    OccasionIdea.newYear => AmansiIcons.star,
    OccasionIdea.ramadan => AmansiIcons.calendar,
    OccasionIdea.tabaski => AmansiIcons.calendar,
    OccasionIdea.independence => AmansiIcons.calendar,
    OccasionIdea.otherFeast => AmansiIcons.calendar,
    OccasionIdea.quietHours => AmansiIcons.time,
    OccasionIdea.matchNight => AmansiIcons.guests,
    OccasionIdea.festival => AmansiIcons.play,
    OccasionIdea.other => AmansiIcons.edit,
  };

  String title(AppLocalizations l10n) => switch (this) {
    OccasionIdea.opening => l10n.occasionOpening,
    OccasionIdea.newDish => l10n.occasionNewDish,
    OccasionIdea.newAddress => l10n.occasionNewAddress,
    OccasionIdea.anniversary => l10n.occasionAnniversary,
    OccasionIdea.newYear => l10n.occasionNewYear,
    OccasionIdea.ramadan => l10n.occasionRamadan,
    OccasionIdea.tabaski => l10n.occasionTabaski,
    OccasionIdea.independence => l10n.occasionIndependence,
    OccasionIdea.otherFeast => l10n.occasionOtherFeast,
    OccasionIdea.quietHours => l10n.occasionQuietHours,
    OccasionIdea.matchNight => l10n.occasionMatchNight,
    OccasionIdea.festival => l10n.occasionFestival,
    OccasionIdea.other => l10n.occasionOther,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    OccasionIdea.opening => l10n.occasionOpeningHint,
    OccasionIdea.newDish => l10n.occasionNewDishHint,
    OccasionIdea.newAddress => l10n.occasionNewAddressHint,
    OccasionIdea.anniversary => l10n.occasionAnniversaryHint,
    OccasionIdea.newYear => l10n.occasionNewYearHint,
    OccasionIdea.ramadan => l10n.occasionRamadanHint,
    OccasionIdea.tabaski => l10n.occasionTabaskiHint,
    OccasionIdea.independence => l10n.occasionIndependenceHint,
    OccasionIdea.otherFeast => l10n.occasionOtherFeastHint,
    OccasionIdea.quietHours => l10n.occasionQuietHoursHint,
    OccasionIdea.matchNight => l10n.occasionMatchNightHint,
    OccasionIdea.festival => l10n.occasionFestivalHint,
    OccasionIdea.other => l10n.occasionOtherHint,
  };

  String proposedName(AppLocalizations l10n) => switch (this) {
    OccasionIdea.opening => l10n.openingOfferName,
    OccasionIdea.anniversary => l10n.anniversaryOfferName,
    OccasionIdea.otherFeast || OccasionIdea.other => '',
    _ => title(l10n),
  };
}
