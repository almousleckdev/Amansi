class ChatAlertText {
  const ChatAlertText._();

  static String title(String language) => language == 'fr' ? 'Nouveau message' : 'New message';

  static String body(String language) => language == 'fr' ? 'Vous avez reçu un nouveau message.' : 'You have a new message.';
}
