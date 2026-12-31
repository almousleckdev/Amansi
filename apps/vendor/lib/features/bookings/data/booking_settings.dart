import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class BookingSettings {
  const BookingSettings({
    required this.acceptsBookings,
    required this.visitMinutes,
    required this.minNoticeHours,
    required this.largestParty,
    this.closedDays = const [],
  });

  factory BookingSettings.fromJson(Map<String, dynamic> json) => BookingSettings(
    acceptsBookings: json['acceptsBookings'] as bool,
    visitMinutes: (json['visitMinutes'] as num).toInt(),
    minNoticeHours: (json['minNoticeHours'] as num).toInt(),
    largestParty: (json['largestParty'] as num).toInt(),
    closedDays: [for (final day in json['closedDays'] as List<dynamic>) DateTime.parse(day as String)],
  );

  static const visitChoices = [60, 90, 120, 150, 180, 210, 240];
  static const noticeChoices = [2, 3, 4, 6, 12, 24, 48];
  static const largestPartyChoices = [2, 4, 6, 8, 10, 12, 15, 20];

  final bool acceptsBookings;
  final int visitMinutes;
  final int minNoticeHours;
  final int largestParty;
  final List<DateTime> closedDays;

  BookingSettings copyWith({
    bool? acceptsBookings,
    int? visitMinutes,
    int? minNoticeHours,
    int? largestParty,
    List<DateTime>? closedDays,
  }) => BookingSettings(
    acceptsBookings: acceptsBookings ?? this.acceptsBookings,
    visitMinutes: visitMinutes ?? this.visitMinutes,
    minNoticeHours: minNoticeHours ?? this.minNoticeHours,
    largestParty: largestParty ?? this.largestParty,
    closedDays: closedDays ?? this.closedDays,
  );

  Map<String, dynamic> toJson() => {
    'acceptsBookings': acceptsBookings,
    'visitMinutes': visitMinutes,
    'minNoticeHours': minNoticeHours,
    'largestParty': largestParty,
    'closedDays': [for (final day in closedDays) formatOperatingDate(day)],
  };
}
