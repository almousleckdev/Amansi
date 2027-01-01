import 'booking_settings.dart';
import 'dining_table.dart';

class BookingSetup {
  const BookingSetup({required this.settings, required this.tables});

  final BookingSettings settings;
  final List<DiningTable> tables;

  BookingSetup withSettings(BookingSettings settings) => BookingSetup(settings: settings, tables: tables);

  List<DiningTable> get unused => _byNumber(tables.where((table) => !table.active));

  Map<int, List<DiningTable>> get bySize {
    final sizes = {for (final table in _inUse) table.table.seats}.toList()..sort();
    return {for (final seats in sizes) seats: _byNumber(_inUse.where((table) => table.table.seats == seats))};
  }

  static List<DiningTable> _byNumber(Iterable<DiningTable> tables) =>
      [...tables]..sort((one, other) => one.table.number.compareTo(other.table.number));

  Iterable<DiningTable> get _inUse => tables.where((table) => table.active);

  int get tablesInUse => _inUse.length;

  int get seatsInUse => _inUse.fold(0, (seats, table) => seats + table.table.seats);

  int get nextNumber =>
      tables.fold(0, (highest, table) => table.table.number > highest ? table.table.number : highest) + 1;
}
