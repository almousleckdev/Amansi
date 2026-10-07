import '../../../l10n/generated/app_localizations.dart';
import '../data/recipient_gender.dart';

String recipientGenderLabel(AppLocalizations l10n, RecipientGender gender) => switch (gender) {
      RecipientGender.male => l10n.genderMr,
      RecipientGender.female => l10n.genderMrs,
    };

String recipientDisplayName(AppLocalizations l10n, String name, RecipientGender? gender) =>
    gender == null ? name : '$name (${recipientGenderLabel(l10n, gender)})';
