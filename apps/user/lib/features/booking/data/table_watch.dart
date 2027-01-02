import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TableWatch {
  const TableWatch({
    required this.id,
    required this.locationId,
    required this.businessName,
    required this.day,
    required this.partySize,
    required this.from,
    required this.until,
    this.openingAt,
  });

  factory TableWatch.fromJson(Map<String, dynamic> json) => TableWatch(
    id: json['id'] as String,
    locationId: json['locationId'] as String,
    businessName: json['businessName'] as String,
    day: DateTime.parse(json['date'] as String),
    partySize: (json['partySize'] as num).toInt(),
    from: _hour(json['from']),
    until: _hour(json['until']),
    openingAt: switch (json['openingAt']) {
      final String moment => DateTime.parse(moment),
      _ => null,
    },
  );

  static String _hour(Object? time) => (time as String).substring(0, 5);

  final String id;
  final String locationId;
  final String businessName;
  final DateTime day;
  final int partySize;
  final String from;
  final String until;
  final DateTime? openingAt;

  bool isFor(String location, DateTime date) =>
      locationId == location && formatOperatingDate(day) == formatOperatingDate(date);
}
