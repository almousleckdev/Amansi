class InboxNotification<T> {
  const InboxNotification({
    required this.id,
    required this.type,
    required this.params,
    required this.createdAt,
    required this.read,
  });

  factory InboxNotification.fromJson(Map<String, dynamic> json, T? Function(String value) parseType) =>
      InboxNotification(
        id: json['id'] as String,
        type: parseType(json['type'] as String),
        params: (json['params'] as Map<String, dynamic>).map((key, value) => MapEntry(key, value as String)),
        createdAt: DateTime.parse(json['createdAt'] as String),
        read: json['read'] as bool,
      );

  final String id;
  final T? type;
  final Map<String, String> params;
  final DateTime createdAt;
  final bool read;
}
