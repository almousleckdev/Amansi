class ChatPlaybackState {
  const ChatPlaybackState({this.messageKey, this.playing = false, this.failed = false, this.position = Duration.zero});

  final String? messageKey;
  final bool playing;
  final bool failed;
  final Duration position;

  ChatPlaybackState copyWith({bool? playing, Duration? position}) => ChatPlaybackState(
    messageKey: messageKey,
    playing: playing ?? this.playing,
    failed: failed,
    position: position ?? this.position,
  );
}
