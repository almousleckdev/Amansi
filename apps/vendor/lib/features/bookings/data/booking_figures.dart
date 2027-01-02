import 'dart:math';

class BookingFigures {
  const BookingFigures({
    required this.people,
    required this.arrived,
    required this.cancelled,
    required this.missed,
    required this.peopleByWeekday,
    required this.roomFilledPercent,
  });

  factory BookingFigures.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    int count(String field) => (current[field] as num).toInt();
    return BookingFigures(
      people: count('people'),
      arrived: count('arrived'),
      cancelled: count('cancelled'),
      missed: count('missed'),
      peopleByWeekday: [
        for (final day in json['weekdays'] as List<dynamic>) ((day as Map<String, dynamic>)['people'] as num).toInt(),
      ],
      roomFilledPercent: (json['roomFilledPercent'] as num?)?.toInt(),
    );
  }

  final int people;
  final int arrived;
  final int cancelled;
  final int missed;
  final List<int> peopleByWeekday;
  final int? roomFilledPercent;

  bool get isEmpty => arrived + cancelled + missed == 0;

  int get busiestDay => peopleByWeekday.indexOf(peopleByWeekday.reduce(max));
}
