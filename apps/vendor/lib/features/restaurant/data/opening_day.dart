class OpeningDay {
  const OpeningDay({required this.weekday, this.isOpen = true, this.opensAt = 8 * 60, this.closesAt = 22 * 60});

  static const _codes = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

  factory OpeningDay.fromJson(Map<String, dynamic> json) => OpeningDay(
    weekday: _codes.indexOf(json['dayOfWeek'] as String) + 1,
    opensAt: _minutesOf(json['opensAt'] as String),
    closesAt: _minutesOf(json['closesAt'] as String),
  );

  static const wholeWeek = [
    OpeningDay(weekday: DateTime.monday),
    OpeningDay(weekday: DateTime.tuesday),
    OpeningDay(weekday: DateTime.wednesday),
    OpeningDay(weekday: DateTime.thursday),
    OpeningDay(weekday: DateTime.friday),
    OpeningDay(weekday: DateTime.saturday),
    OpeningDay(weekday: DateTime.sunday),
  ];

  static List<OpeningDay> weekFromJson(List<dynamic> json) {
    final open = [for (final day in json) OpeningDay.fromJson(day as Map<String, dynamic>)];
    return [
      for (final day in wholeWeek)
        open.where((known) => known.weekday == day.weekday).firstOrNull ?? day.copyWith(isOpen: false),
    ];
  }

  static List<Map<String, dynamic>> weekToJson(List<OpeningDay> week) => [
    for (final day in week)
      if (day.isOpen) day.toJson(),
  ];

  static int _minutesOf(String clock) {
    final parts = clock.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  final int weekday;
  final bool isOpen;
  final int opensAt;
  final int closesAt;

  bool get hasValidHours => !isOpen || opensAt != closesAt;

  bool get closesNextDay => closesAt < opensAt;

  OpeningDay copyWith({bool? isOpen, int? opensAt, int? closesAt}) => OpeningDay(
    weekday: weekday,
    isOpen: isOpen ?? this.isOpen,
    opensAt: opensAt ?? this.opensAt,
    closesAt: closesAt ?? this.closesAt,
  );

  Map<String, dynamic> toJson() => {
    'dayOfWeek': _codes[weekday - 1],
    'opensAt': clockLabel(opensAt),
    'closesAt': clockLabel(closesAt),
  };

  static String clockLabel(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
}
