import 'push_settings_strings.dart';

class EnglishPushSettingsStrings extends PushSettingsStrings {
  const EnglishPushSettingsStrings();

  @override
  String get title => 'Push notifications';
  @override
  String get allowed => 'Allowed on this phone';
  @override
  String get blocked => 'Blocked in your phone settings';
  @override
  String get notAsked => 'Your phone has not been asked yet';
  @override
  String get openPhoneSettings => 'Open phone settings';
}
