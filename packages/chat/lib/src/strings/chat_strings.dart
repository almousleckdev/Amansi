import 'package:flutter/widgets.dart';

import '../models/chat_message.dart';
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
  String tableChanged(ChatMessage message) =>
      message.mine ? tableGiven(message.body ?? '') : newTable(message.body ?? '');
  String tableGiven(String tables);
  String newTable(String tables);
  List<String> get bookingReplies;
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
  String get call;
  String get callBack;

  String get callAgain;
  String get outgoingCall;
  String get incomingCall;
  String get missedCall;
  String get callAnswered;
  String get callRejected;
  String get callNoAnswer;
  String get callFailed;
  String unreadMessages(int count);
  String pastOrders(int count);
  String orderLabel(String reference);
  String shortDate(DateTime date);
  String longDate(DateTime date);

  String callTitle(ChatMessage message) {
    if (message.isMissedCall) return missedCall;
    return message.mine ? outgoingCall : incomingCall;
  }
}
