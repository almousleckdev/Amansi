class ChatVoiceNote {
  const ChatVoiceNote.recorded({required String path, required this.duration}) : localPath = path, url = null;

  const ChatVoiceNote.received({required String this.url, required this.duration}) : localPath = null;

  static ChatVoiceNote? fromJson(Map<String, dynamic> json) {
    final url = json['voiceUrl'] as String?;
    if (url == null) return null;
    final milliseconds = (json['voiceDurationMs'] as num?)?.toInt() ?? 0;
    return ChatVoiceNote.received(
      url: url,
      duration: Duration(milliseconds: milliseconds),
    );
  }

  final String? url;
  final String? localPath;
  final Duration duration;
}
