import '../../restaurant/data/opening_day.dart';

class PromotionHours {
  const PromotionHours({required this.weekdays, this.from, this.until});

  static const everyDay = {1, 2, 3, 4, 5, 6, 7};
  static const _names = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

  static PromotionHours? fromJson(Map<String, dynamic> json) {
    final days = json['activeDays'] as List<dynamic>?;
    if (days == null) return null;
    return PromotionHours(
      weekdays: {for (final day in days) _names.indexOf(day as String) + 1},
      from: _minutesOf(json['activeFrom'] as String?),
      until: _minutesOf(json['activeUntil'] as String?),
    );
  }

  static int? _minutesOf(String? clock) => clock == null ? null : OpeningDay.minutesOf(clock);

  final Set<int> weekdays;
  final int? from;
  final int? until;

  bool get isEveryDay => weekdays.length == everyDay.length;

  bool get isWholeDay => from == null || until == null;

  bool get isValid => weekdays.isNotEmpty && (isWholeDay || from != until);

  Map<String, dynamic> toJson() => {
    'activeDays': [
      for (final day in [...weekdays]..sort()) _names[day - 1],
    ],
    'activeFrom': isWholeDay ? null : OpeningDay.clockLabel(from!),
    'activeUntil': isWholeDay ? null : OpeningDay.clockLabel(until!),
  };
}
