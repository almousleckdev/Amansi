import 'location_status.dart';
import 'opening_day.dart';
import 'restaurant_address.dart';

class RestaurantLocation {
  const RestaurantLocation({
    required this.id,
    required this.address,
    required this.status,
    required this.openingDays,
    required this.bookingSeats,
  });

  factory RestaurantLocation.fromJson(Map<String, dynamic> json) => RestaurantLocation(
    id: json['id'] as String,
    address: RestaurantAddress.fromJson(json),
    status: LocationStatus.fromApi(json['status'] as String),
    openingDays: OpeningDay.weekFromJson(json['openingHours'] as List<dynamic>),
    bookingSeats: (json['bookingCapacityPerSlot'] as num).toInt(),
  );

  final String id;
  final RestaurantAddress address;
  final LocationStatus status;
  final List<OpeningDay> openingDays;
  final int bookingSeats;

  String get name => address.name;

  bool get online => status == LocationStatus.open;

  int get daysOpen => openingDays.where((day) => day.isOpen).length;

  bool get hasOpeningHours => daysOpen > 0;

  RestaurantLocation copyWith({RestaurantAddress? address, LocationStatus? status, List<OpeningDay>? openingDays}) =>
      RestaurantLocation(
        id: id,
        address: address ?? this.address,
        status: status ?? this.status,
        openingDays: openingDays ?? this.openingDays,
        bookingSeats: bookingSeats,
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
