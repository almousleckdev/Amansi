import '../../../../l10n/generated/app_localizations.dart';

class DocumentLabel {
  const DocumentLabel._();

  static String of(AppLocalizations l10n, String type) => switch (type) {
    'PROFILE_PHOTO' => l10n.onbDocPhoto,
    'NATIONAL_ID_FRONT' => l10n.onbDocIdFront,
    'NATIONAL_ID_BACK' => l10n.onbDocIdBack,
    'LICENSE_FRONT' => l10n.onbDocLicenseFront,
    'LICENSE_BACK' => l10n.onbDocLicenseBack,
    'VEHICLE_REGISTRATION' => l10n.onbDocRegistration,
    'INSURANCE' => l10n.onbDocInsurance,
    'COMMERCIAL_PERMIT' => l10n.onbDocCommercialPermit,
    'HEALTH_CERTIFICATE' => l10n.documentHealthCertificate,
    _ => type,
  };
}
