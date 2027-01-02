import 'package:amansi_bookings/amansi_bookings.dart';

class TableChoice {
  const TableChoice({required this.table, required this.free, required this.proposed});

  factory TableChoice.fromJson(Map<String, dynamic> json) =>
      TableChoice(table: BookingTable.fromJson(json), free: json['free'] as bool, proposed: json['proposed'] as bool);

  static List<TableChoice> listFromJson(Object? json) => [
    for (final choice in json as List<dynamic>) TableChoice.fromJson(choice as Map<String, dynamic>),
  ];

  final BookingTable table;
  final bool free;
  final bool proposed;
}
