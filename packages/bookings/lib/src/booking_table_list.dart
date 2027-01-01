import 'booking_table.dart';
import 'strings/booking_strings.dart';

extension BookingTableList on Iterable<BookingTable> {
  List<int> get numbers => [for (final table in this) table.number];

  String names(BookingStrings strings) => strings.tables(numbers);

  int get seats => fold(0, (total, table) => total + table.seats);

  String get areas => {for (final table in this) ?table.area}.join(', ');
}
