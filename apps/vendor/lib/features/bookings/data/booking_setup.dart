import 'booking_settings.dart';
import 'dining_table.dart';

class BookingSetup {
  const BookingSetup({required this.settings, required this.tables});

  final BookingSettings settings;
  final List<DiningTable> tables;

  Iterable<DiningTable> get _inUse => tables.where((table) => table.active);

  int get tablesInUse => _inUse.length;

  int get seatsInUse => _inUse.fold(0, (seats, table) => seats + table.table.seats);

  int get nextNumber =>
      tables.fold(0, (highest, table) => table.table.number > highest ? table.table.number : highest) + 1;
}
