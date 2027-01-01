import '../data/table_dto.dart';
import '../data/table_visit.dart';

class TablePlace {
  const TablePlace({
    required this.locationId,
    required this.restaurantName,
    required this.tableNumber,
    required this.people,
    this.code,
    this.visitId,
    this.takesOrders = true,
  });

  factory TablePlace.scanned(String code, TableDto table, {required int people}) => TablePlace(
    locationId: table.location.id,
    restaurantName: table.location.businessDisplayName,
    tableNumber: table.number,
    people: people,
    code: code,
    takesOrders: table.takesOrders,
  );

  factory TablePlace.visited(TableVisit visit) => TablePlace(
    locationId: visit.restaurant.locationId,
    restaurantName: visit.restaurant.businessName,
    tableNumber: visit.tableNumber,
    people: visit.partySize,
    visitId: visit.id,
  );

  final String locationId;
  final String restaurantName;
  final int tableNumber;
  final int people;
  final String? code;
  final String? visitId;
  final bool takesOrders;

  String get basketKey => '$locationId/$tableNumber';
}
