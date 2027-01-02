import 'inbox_strings.dart';

class FrenchInboxStrings extends InboxStrings {
  const FrenchInboxStrings();

  @override
  String get clearAll => 'Tout effacer';
  @override
  String get clearTitle => 'Effacer toutes les notifications ?';
  @override
  String get clearMessage => 'Elles disparaîtront de votre liste. Vos commandes ne changent pas.';
  @override
  String get clearForTeamMessage => 'Elles disparaîtront pour toute votre équipe. Vos commandes ne changent pas.';
  @override
  String get cancel => 'Annuler';
}
