import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class TableWatchRequest {
  const TableWatchRequest({
    required this.locationId,
    required this.day,
    required this.partySize,
    required this.from,
    required this.until,
  });

  final String locationId;
  final DateTime day;
  final int partySize;
  final String from;
  final String until;

  Map<String, dynamic> toJson() => {
    'locationId': locationId,
    'date': formatOperatingDate(day),
    'partySize': partySize,
    'from': from,
    'until': until,
  };
}
