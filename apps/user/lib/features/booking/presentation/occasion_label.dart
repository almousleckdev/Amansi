import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_dtos.dart';

String occasionLabel(AppLocalizations l10n, Occasion occasion) => switch (occasion) {
      Occasion.dinner => l10n.occasionDinner,
      Occasion.lunch => l10n.occasionLunch,
      Occasion.birthday => l10n.occasionBirthday,
      Occasion.anniversary => l10n.occasionAnniversary,
      Occasion.business => l10n.occasionBusiness,
      Occasion.other => l10n.occasionOther,
    };
