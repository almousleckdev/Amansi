import 'call_strings.dart';

class FrenchCallStrings extends CallStrings {
  const FrenchCallStrings();

  @override
  String get naddinaCall => 'Appel Naddina';
  @override
  String get calling => 'Appel en cours…';
  @override
  String get ringing => 'Ça sonne…';
  @override
  String get incoming => 'Appel entrant';
  @override
  String get connecting => 'Connexion…';
  @override
  String get reconnecting => 'Reconnexion…';
  @override
  String get ended => 'Appel terminé';
  @override
  String get rejected => 'Appel refusé';
  @override
  String get noAnswer => 'Sans réponse';
  @override
  String get failed => 'L\'appel a échoué';
  @override
  String get timeLimit => 'Durée maximale atteinte';
  @override
  String get orderEnded => 'La commande est terminée';
  @override
  String get connectionLost => 'Connexion perdue';
  @override
  String get almostOver => 'L\'appel se termine dans quelques secondes';
  @override
  String get answer => 'Répondre';
  @override
  String get decline => 'Refuser';
  @override
  String get hangUp => 'Raccrocher';
  @override
  String get mute => 'Couper le micro';
  @override
  String get unmute => 'Activer le micro';
  @override
  String get speaker => 'Haut-parleur';
  @override
  String get earpiece => 'Écouteur';
  @override
  String get close => 'Fermer';
  @override
  String get openSettings => 'Réglages';
  @override
  String get notNow => 'Plus tard';
  @override
  String get microphoneTitle => 'Micro nécessaire';
  @override
  String get microphoneMessage =>
      'Autorisez le micro dans les réglages du téléphone pour passer et recevoir des appels.';
  @override
  String get fullScreenTitle => 'Appels sur écran verrouillé';
  @override
  String get fullScreenMessage =>
      'Autorisez Naddina à afficher les appels en plein écran. Sans cela, un appel s\'affiche seulement comme une notification.';
  @override
  String get contactSupport => 'Support Naddina';
  @override
  String get phoneCallTitle => 'Appel dans l\'application impossible';
  @override
  String get phoneCallMessage => 'Voulez-vous appeler avec votre téléphone ? Votre opérateur peut facturer cet appel.';
  @override
  String get phoneCallConfirm => 'Appeler';
  @override
  String get busyProblem => 'Cette personne est déjà en appel. Réessayez dans un instant.';
  @override
  String get notSupportedProblem =>
      'Cette personne ne peut pas recevoir d\'appel pour le moment. Envoyez-lui un message.';
  @override
  String get unavailableProblem => 'Les appels sont indisponibles pour le moment.';
  @override
  String get tooManyProblem => 'Trop d\'appels en peu de temps. Réessayez dans quelques minutes.';
  @override
  String get notAllowedProblem => 'L\'appel n\'est plus possible pour cette commande.';
  @override
  String get networkProblem => 'Vérifiez votre connexion internet et réessayez.';
}
