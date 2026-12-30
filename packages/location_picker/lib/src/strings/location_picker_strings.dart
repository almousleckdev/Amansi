import 'package:flutter/widgets.dart';

import 'english_location_picker_strings.dart';
import 'french_location_picker_strings.dart';

abstract class LocationPickerStrings {
  const LocationPickerStrings();

  static LocationPickerStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishLocationPickerStrings()
      : const FrenchLocationPickerStrings();

  String get searchHint;
  String get searchUnavailable;
  String get useThisLocation;
  String get gpsDisabled;
  String get permissionReason;
  String get tryAgain;
  String get openSettings;
  String get locationUnavailable;
}
