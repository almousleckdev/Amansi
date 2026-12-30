import 'location_status.dart';
import 'opening_day.dart';

class RestaurantLocation {
  const RestaurantLocation({
    required this.id,
    required this.name,
    required this.status,
    this.openingDays = OpeningDay.wholeWeek,
  });

  factory RestaurantLocation.fromJson(Map<String, dynamic> json) => RestaurantLocation(
    id: json['id'] as String,
    name: json['name'] as String,
    status: LocationStatus.fromApi(json['status'] as String),
    openingDays: OpeningDay.weekFromJson(json['openingHours'] as List<dynamic>),
  );

  final String id;
  final String name;
  final LocationStatus status;
  final List<OpeningDay> openingDays;

  bool get online => status == LocationStatus.open;

  RestaurantLocation copyWith({LocationStatus? status, List<OpeningDay>? openingDays}) => RestaurantLocation(
    id: id,
    name: name,
    status: status ?? this.status,
    openingDays: openingDays ?? this.openingDays,
  );

  int? closingTimeAt(DateTime moment) {
    final minutes = _minutesOf(moment);
    final today = _dayOf(moment.weekday);
    if (today != null && minutes >= today.opensAt && (today.closesNextDay || minutes < today.closesAt)) {
      return today.closesAt;
    }
    final yesterday = _dayOf(moment.weekday == DateTime.monday ? DateTime.sunday : moment.weekday - 1);
    final stillOpen = yesterday != null && yesterday.closesNextDay && minutes < yesterday.closesAt;
    return stillOpen ? yesterday.closesAt : null;
  }

  OpeningDay? nextOpeningAfter(DateTime moment) {
    final minutes = _minutesOf(moment);
    for (var ahead = 0; ahead <= DateTime.daysPerWeek; ahead++) {
      final day = _dayOf((moment.weekday - 1 + ahead) % DateTime.daysPerWeek + 1);
      if (day != null && (ahead > 0 || day.opensAt > minutes)) return day;
    }
    return null;
  }

  bool opensLaterToday(DateTime moment) => (_dayOf(moment.weekday)?.opensAt ?? 0) > _minutesOf(moment);

  OpeningDay? _dayOf(int weekday) => openingDays.where((day) => day.isOpen && day.weekday == weekday).firstOrNull;

  static int _minutesOf(DateTime moment) => moment.hour * 60 + moment.minute;
}
