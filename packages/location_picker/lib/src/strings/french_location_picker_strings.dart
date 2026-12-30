import 'location_picker_strings.dart';

class FrenchLocationPickerStrings extends LocationPickerStrings {
  const FrenchLocationPickerStrings();

  @override
  String get searchHint => 'Rechercher une adresse';

  @override
  String get searchUnavailable => 'Recherche indisponible pour le moment.';

  @override
  String get useThisLocation => 'Utiliser cette position';

  @override
  String get gpsDisabled => 'Le GPS est désactivé.';

  @override
  String get permissionReason => 'Naddina utilise votre position pour vous trouver plus vite.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get locationUnavailable => 'Position indisponible.';
}
