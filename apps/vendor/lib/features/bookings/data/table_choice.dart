import 'package:amansi_bookings/amansi_bookings.dart';

class TableChoice {
  const TableChoice({required this.table, required this.free, required this.proposed});

  factory TableChoice.fromJson(Map<String, dynamic> json) =>
      TableChoice(table: BookingTable.fromJson(json), free: json['free'] as bool, proposed: json['proposed'] as bool);

  final BookingTable table;
  final bool free;
  final bool proposed;
}
