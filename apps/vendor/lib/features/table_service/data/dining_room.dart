import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../bookings/data/dining_table.dart';
import 'table_visit.dart';

class DiningRoom {
  const DiningRoom({required this.takesOrders, required this.tables, required this.visits});

  final bool takesOrders;
  final List<DiningTable> tables;
  final List<TableVisit> visits;

  TableVisit? visitAt(DiningTable table) => visits.where((visit) => visit.tableId == table.table.id).firstOrNull;

  MoneyDto? get dueInCash => visits.isEmpty
      ? null
      : MoneyDto(
          amountMinorUnits: visits.fold(0, (sum, visit) => sum + visit.dueInCash.amountMinorUnits),
          currency: visits.first.dueInCash.currency,
        );
}
