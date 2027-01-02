import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../bookings/data/dining_table.dart';
import 'table_visit.dart';

class DiningRoom {
  const DiningRoom({required this.takesOrders, required this.tables, required this.visits});

  final bool takesOrders;
  final List<DiningTable> tables;
  final List<TableVisit> visits;

  List<TableVisit> get takenTables => [...visits]
    ..sort((a, b) {
      int urgency(TableVisit visit) => visit.openCall == null ? visit.state.index : -1;
      final byUrgency = urgency(a).compareTo(urgency(b));
      return byUrgency == 0 ? a.tableNumber.compareTo(b.tableNumber) : byUrgency;
    });

  List<DiningTable> get freeTables {
    final taken = {for (final visit in visits) visit.tableId};
    return [
      for (final table in tables)
        if (!taken.contains(table.table.id)) table,
    ];
  }

  MoneyDto? get dueInCash => visits.isEmpty
      ? null
      : MoneyDto(
          amountMinorUnits: visits.fold(0, (sum, visit) => sum + visit.dueInCash.amountMinorUnits),
          currency: visits.first.dueInCash.currency,
        );
}
