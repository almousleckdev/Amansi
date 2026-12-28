import 'chat_call_outcome.dart';

class ChatCallNote {
  const ChatCallNote({required this.outcome, this.duration});

  static ChatCallNote? fromJson(Map<String, dynamic> json) {
    final outcome = json['callOutcome'] as String?;
    if (outcome == null) return null;
    final milliseconds = (json['callDurationMs'] as num?)?.toInt();
    return ChatCallNote(
      outcome: ChatCallOutcome.parse(outcome),
      duration: milliseconds == null ? null : Duration(milliseconds: milliseconds),
    );
  }

  final ChatCallOutcome outcome;
  final Duration? duration;
}
