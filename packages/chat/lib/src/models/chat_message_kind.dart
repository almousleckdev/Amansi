enum ChatMessageKind {
  text,
  image,
  voice;

  static ChatMessageKind parse(String? value) => switch (value) {
    'IMAGE' => image,
    'VOICE' => voice,
    _ => text,
  };

  String get apiValue => name.toUpperCase();
}
