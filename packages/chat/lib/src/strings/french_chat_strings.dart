import 'chat_strings.dart';

class FrenchChatStrings extends ChatStrings {
  const FrenchChatStrings();

  @override
  String get messagesTitle => 'Messages';
  @override
  String get typing => 'écrit…';
  @override
  String get online => 'En ligne';
  @override
  String get offline => 'Hors ligne';
  @override
  String get writeMessage => 'Écrire un message';
  @override
  String get sendTooltip => 'Envoyer';
  @override
  String get attachTooltip => 'Ajouter une photo';
  @override
  String get takePhoto => 'Prendre une photo';
  @override
  String get choosePhoto => 'Choisir dans la galerie';
  @override
  String get cancel => 'Annuler';
  @override
  String get today => "Aujourd'hui";
  @override
  String get yesterday => 'Hier';
  @override
  String get photo => 'Photo';
  @override
  String get voiceMessage => 'Message vocal';
  @override
  String get recordVoice => 'Enregistrer un message vocal';
  @override
  String get deleteRecording => 'Supprimer l\'enregistrement';
  @override
  String get playVoice => 'Écouter';
  @override
  String get pauseVoice => 'Mettre en pause';
  @override
  String get voiceUnavailable => 'Message vocal indisponible';
  @override
  String get voiceTooShort => 'Message trop court. Enregistrez au moins une seconde.';
  @override
  String get microphoneRefused => 'Autorisez le micro dans les réglages du téléphone pour envoyer un message vocal.';
  @override
  String get recordingFailed => 'L\'enregistrement n\'a pas pu démarrer. Réessayez.';
  @override
  String get tapToRetry => 'Non envoyé. Touchez pour réessayer';
  @override
  String get sending => 'Envoi…';
  @override
  String get endedNotice => "L'échange est terminé. Vous pouvez relire la conversation.";
  @override
  String get riderNotAssignedNotice => 'Aucun livreur n\'a encore accepté cette commande.';
  @override
  String get beforePickupNotice =>
      'Vous pourrez discuter avec le livreur une fois la commande récupérée au restaurant.';
  @override
  String get cannotSendNotice => 'Vous ne pouvez pas envoyer de messages dans cette conversation.';
  @override
  String get loadError => 'Impossible de charger vos messages.';
  @override
  String get tryAgain => 'Réessayer';
  @override
  String get startTheConversation => 'Aucun message pour le moment. Dites bonjour.';
  @override
  String get noOlderMessages => 'Début de la conversation';
  @override
  String get ended => 'Terminée';
  @override
  String get you => 'Vous';
  @override
  String get imageUnavailable => 'Photo indisponible';
  @override
  String get sendFailed => 'Le message n\'a pas pu être envoyé.';
  @override
  String get deleteConversation => 'Supprimer';
  @override
  String get deleteConversationTitle => 'Supprimer cette conversation ?';
  @override
  String get deleteConversationMessage =>
      'Elle disparaîtra de vos messages. L\'autre personne garde sa copie et la conversation revient si elle vous écrit à nouveau.';
  @override
  String get deleteFailed => 'La conversation n\'a pas pu être supprimée. Réessayez.';
  @override
  String get call => 'Appeler';
  @override
  String get callBack => 'Rappeler';
  @override
  String get callAgain => 'Rappeler';
  @override
  String get outgoingCall => 'Appel sortant';
  @override
  String get incomingCall => 'Appel entrant';
  @override
  String get missedCall => 'Appel manqué';
  @override
  String get callAnswered => 'Répondu';
  @override
  String get callRejected => 'Refusé';
  @override
  String get callNoAnswer => 'Sans réponse';
  @override
  String get callFailed => 'Échec';
  @override
  String tableGiven(String tables) => 'Nouvelle table donnée : $tables';
  @override
  String newTable(String tables) => 'Votre nouvelle table : $tables';
  @override
  List<String> get bookingReplies => const [
    'Votre table est prête.',
    'Nous vous attendons.',
    'Nous avons un peu de retard, merci de patienter.',
  ];
  @override
  String unreadMessages(int count) => count == 1 ? '1 message non lu' : '$count messages non lus';
  @override
  String pastOrders(int count) => 'Commandes passées ($count)';
  @override
  String orderLabel(String reference) => 'Commande $reference';
  @override
  String shortDate(DateTime date) => '${date.day} ${_shortMonths[date.month - 1]}';
  @override
  String longDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

  static const _shortMonths = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];
  static const _months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
}
