enum ChatMessageKind {
  text,
  image,
  voice,
  call;

  static ChatMessageKind parse(String? value) => switch (value) {
    'IMAGE' => image,
    'VOICE' => voice,
    'CALL' => call,
    _ => text,
  };

  String get apiValue => name.toUpperCase();
}
