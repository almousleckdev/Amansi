import 'package:flutter/widgets.dart';

import 'english_chat_strings.dart';
import 'french_chat_strings.dart';

abstract class ChatStrings {
  const ChatStrings();

  static ChatStrings of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? const EnglishChatStrings() : const FrenchChatStrings();

  String get messagesTitle;
  String get typing;
  String get online;
  String get offline;
  String get writeMessage;
  String get sendTooltip;
  String get attachTooltip;
  String get takePhoto;
  String get choosePhoto;
  String get cancel;
  String get today;
  String get yesterday;
  String get photo;
  String get voiceMessage;
  String get recordVoice;
  String get deleteRecording;
  String get playVoice;
  String get pauseVoice;
  String get voiceUnavailable;
  String get voiceTooShort;
  String get microphoneRefused;
  String get recordingFailed;
  String get tapToRetry;
  String get sending;
  String get endedNotice;
  String get riderNotAssignedNotice;
  String get beforePickupNotice;
  String get cannotSendNotice;
  String get loadError;
  String get tryAgain;
  String get startTheConversation;
  String get noOlderMessages;
  String get ended;
  String get you;
  String get imageUnavailable;
  String get sendFailed;
  String get deleteConversation;
  String get deleteConversationTitle;
  String get deleteConversationMessage;
  String get deleteFailed;
  String get noOrderToChat;
  String pastOrders(int count);
  String orderLabel(String reference);
  String shortDate(DateTime date);
  String longDate(DateTime date);
}
