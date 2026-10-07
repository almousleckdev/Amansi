
class DayHoursDto {
  const DayHoursDto({required this.weekday, required this.opensAt, required this.closesAt});

  factory DayHoursDto.fromJson(Map<String, dynamic> json) => DayHoursDto(
        weekday: _weekdays[json['day'] as String]!,
        opensAt: _clock(json['opensAt'] as String),
        closesAt: _clock(json['closesAt'] as String),
      );

  static const _weekdays = {
    'MONDAY': DateTime.monday,
    'TUESDAY': DateTime.tuesday,
    'WEDNESDAY': DateTime.wednesday,
    'THURSDAY': DateTime.thursday,
    'FRIDAY': DateTime.friday,
    'SATURDAY': DateTime.saturday,
    'SUNDAY': DateTime.sunday,
  };

  static String _clock(String time) => time.substring(0, 5);

  final int weekday;
  final String opensAt;
  final String closesAt;
}
