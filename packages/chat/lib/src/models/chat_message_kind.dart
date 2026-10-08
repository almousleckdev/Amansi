enum ChatMessageKind {
  text,
  image;

  static ChatMessageKind parse(String? value) => value == 'IMAGE' ? image : text;

  String get apiValue => name.toUpperCase();
}
