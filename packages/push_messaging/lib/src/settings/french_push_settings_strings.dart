import 'push_settings_strings.dart';

class FrenchPushSettingsStrings extends PushSettingsStrings {
  const FrenchPushSettingsStrings();

  @override
  String get title => 'Notifications push';
  @override
  String get allowed => 'Autorisées sur ce téléphone';
  @override
  String get blocked => 'Bloquées dans les réglages du téléphone';
  @override
  String get notAsked => "Votre téléphone n'a pas encore été sollicité";
  @override
  String get openPhoneSettings => 'Ouvrir les réglages du téléphone';
}
