import 'notification_type.dart';

class NotificationDto {
  const NotificationDto({
    required this.id,
    required this.type,
    required this.params,
    required this.createdAt,
    required this.read,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) => NotificationDto(
        id: json['id'] as String,
        type: NotificationType.tryParse(json['type'] as String),
        params: (json['params'] as Map<String, dynamic>).map((key, value) => MapEntry(key, value as String)),
        createdAt: DateTime.parse(json['createdAt'] as String),
        read: json['read'] as bool,
      );

  final String id;
  final NotificationType? type;
  final Map<String, String> params;
  final DateTime createdAt;
  final bool read;
}
