import 'package:amansi_bookings/amansi_bookings.dart';

class DiningTable {
  const DiningTable({required this.table, required this.active, required this.link});

  factory DiningTable.fromJson(Map<String, dynamic> json) =>
      DiningTable(table: BookingTable.fromJson(json), active: json['active'] as bool, link: json['link'] as String);

  static const highestNumber = 999;
  static const mostSeats = 20;
  static const longestArea = 40;

  final BookingTable table;
  final bool active;
  final String link;
}
