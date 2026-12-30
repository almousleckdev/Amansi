class OpeningDay {
  const OpeningDay({required this.weekday, this.isOpen = true, this.opensAt = 8 * 60, this.closesAt = 22 * 60});

  static const _codes = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

  static const wholeWeek = [
    OpeningDay(weekday: DateTime.monday),
    OpeningDay(weekday: DateTime.tuesday),
    OpeningDay(weekday: DateTime.wednesday),
    OpeningDay(weekday: DateTime.thursday),
    OpeningDay(weekday: DateTime.friday),
    OpeningDay(weekday: DateTime.saturday),
    OpeningDay(weekday: DateTime.sunday),
  ];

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
