enum ChatMessageStatus {
  sent,
  delivered,
  read;

  static ChatMessageStatus parse(String? value) => switch (value) {
    'READ' => read,
    'DELIVERED' => delivered,
    _ => sent,
  };
}
