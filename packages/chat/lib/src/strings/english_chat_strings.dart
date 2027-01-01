import 'chat_strings.dart';

class EnglishChatStrings extends ChatStrings {
  const EnglishChatStrings();

  @override
  String get messagesTitle => 'Messages';
  @override
  String get typing => 'typing…';
  @override
  String get online => 'Online';
  @override
  String get offline => 'Offline';
  @override
  String get writeMessage => 'Write a message';
  @override
  String get sendTooltip => 'Send';
  @override
  String get attachTooltip => 'Add a photo';
  @override
  String get takePhoto => 'Take a photo';
  @override
  String get choosePhoto => 'Choose from gallery';
  @override
  String get cancel => 'Cancel';
  @override
  String get today => 'Today';
  @override
  String get yesterday => 'Yesterday';
  @override
  String get photo => 'Photo';
  @override
  String get voiceMessage => 'Voice message';
  @override
  String get recordVoice => 'Record a voice message';
  @override
  String get deleteRecording => 'Delete the recording';
  @override
  String get playVoice => 'Play';
  @override
  String get pauseVoice => 'Pause';
  @override
  String get voiceUnavailable => 'Voice message unavailable';
  @override
  String get voiceTooShort => 'Too short. Record for at least one second.';
  @override
  String get microphoneRefused => 'Allow the microphone in your phone settings to send a voice message.';
  @override
  String get recordingFailed => 'The recording could not start. Try again.';
  @override
  String get tapToRetry => 'Not sent. Tap to retry';
  @override
  String get sending => 'Sending…';
  @override
  String get endedNotice => 'This exchange has ended. You can still read the conversation.';
  @override
  String get riderNotAssignedNotice => 'A rider has not accepted this order yet.';
  @override
  String get beforePickupNotice => 'You can chat with the rider once the order has been picked up from the restaurant.';
  @override
  String get cannotSendNotice => 'You cannot send messages in this chat.';
  @override
  String get loadError => 'We could not load your messages.';
  @override
  String get tryAgain => 'Try again';
  @override
  String get startTheConversation => 'No messages yet. Say hello.';
  @override
  String get noOlderMessages => 'Start of the conversation';
  @override
  String get ended => 'Ended';
  @override
  String get you => 'You';
  @override
  String get imageUnavailable => 'Photo unavailable';
  @override
  String get sendFailed => 'The message could not be sent.';
  @override
  String get deleteConversation => 'Delete';
  @override
  String get deleteConversationTitle => 'Delete this conversation?';
  @override
  String get deleteConversationMessage =>
      'It will disappear from your messages. The other person keeps their copy, and the conversation comes back if they write to you again.';
  @override
  String get deleteFailed => 'The conversation could not be deleted. Try again.';
  @override
  String get call => 'Call';
  @override
  String get callBack => 'Call back';
  @override
  String get callAgain => 'Call again';
  @override
  String get outgoingCall => 'Outgoing call';
  @override
  String get incomingCall => 'Incoming call';
  @override
  String get missedCall => 'Missed call';
  @override
  String get callAnswered => 'Answered';
  @override
  String get callRejected => 'Declined';
  @override
  String get callNoAnswer => 'No answer';
  @override
  String get callFailed => 'Failed';
  @override
  String tableGiven(String tables) => 'New table given: $tables';
  @override
  String newTable(String tables) => 'Your new table: $tables';
  @override
  List<String> get bookingReplies => const [
    'Your table is ready.',
    'We are expecting you.',
    'We are running a little late, thank you for waiting.',
  ];
  @override
  String unreadMessages(int count) => count == 1 ? '1 unread message' : '$count unread messages';
  @override
  String pastOrders(int count) => 'Past orders ($count)';
  @override
  String orderLabel(String reference) => 'Order $reference';
  @override
  String shortDate(DateTime date) => '${_shortMonths[date.month - 1]} ${date.day}';
  @override
  String longDate(DateTime date) => '${_months[date.month - 1]} ${date.day}, ${date.year}';

  static const _shortMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}
