import 'booking_settings.dart';
import 'dining_table.dart';

class BookingSetup {
  const BookingSetup({required this.settings, required this.tables});

  final BookingSettings settings;
  final List<DiningTable> tables;

  BookingSetup withSettings(BookingSettings settings) => BookingSetup(settings: settings, tables: tables);

  List<DiningTable> get inUse => _byNumber(_inUse);

  Map<String?, List<DiningTable>> get inUseByArea {
    final areas = <String?, List<DiningTable>>{};
    for (final table in inUse) {
      areas.putIfAbsent(table.table.area, () => []).add(table);
    }
    return areas;
  }

  List<DiningTable> get unused => _byNumber(tables.where((table) => !table.active));

  Set<int> get numbersInUse => {for (final table in _inUse) table.table.number};

  static List<DiningTable> _byNumber(Iterable<DiningTable> tables) =>
      [...tables]..sort((one, other) => one.table.number.compareTo(other.table.number));

  Iterable<DiningTable> get _inUse => tables.where((table) => table.active);

  int get tablesInUse => _inUse.length;

  int get seatsInUse => _inUse.fold(0, (seats, table) => seats + table.table.seats);

  int get nextNumber =>
      tables.fold(0, (highest, table) => table.table.number > highest ? table.table.number : highest) + 1;
}
