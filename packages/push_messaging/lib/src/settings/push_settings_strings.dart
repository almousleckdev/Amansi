import 'package:flutter/widgets.dart';

import '../push_permission_status.dart';
import 'english_push_settings_strings.dart';
import 'french_push_settings_strings.dart';

abstract class PushSettingsStrings {
  const PushSettingsStrings();

  static PushSettingsStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishPushSettingsStrings()
      : const FrenchPushSettingsStrings();

  String get title;
  String get allowed;
  String get blocked;
  String get notAsked;
  String get openPhoneSettings;

  String describe(PushPermissionStatus status) => switch (status) {
    PushPermissionStatus.granted => allowed,
    PushPermissionStatus.denied => blocked,
    PushPermissionStatus.notDetermined => notAsked,
  };
}
