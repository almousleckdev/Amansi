import 'package:amansi_bookings/amansi_bookings.dart';

class TablePick {
  const TablePick({required this.tables, this.word});

  final List<BookingTable> tables;
  final String? word;

  List<String> get ids => [for (final table in tables) table.id];
}
