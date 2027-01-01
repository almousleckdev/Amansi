enum ChatMessageKind {
  text('TEXT'),
  image('IMAGE'),
  voice('VOICE'),
  call('CALL'),
  tableChanged('TABLE_CHANGED');

  const ChatMessageKind(this.apiValue);

  final String apiValue;

  static ChatMessageKind parse(String? value) =>
      values.firstWhere((kind) => kind.apiValue == value, orElse: () => text);

  bool get isNote => this == call || this == tableChanged;
}
