import 'notification_dto.dart';

class NotificationPageDto {
  const NotificationPageDto({required this.items, required this.page, required this.size, required this.total});

  factory NotificationPageDto.fromJson(Map<String, dynamic> json) => NotificationPageDto(
        items: (json['items'] as List).map((item) => NotificationDto.fromJson(item as Map<String, dynamic>)).toList(),
        page: (json['page'] as num).toInt(),
        size: (json['size'] as num).toInt(),
        total: (json['total'] as num).toInt(),
      );

  final List<NotificationDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
