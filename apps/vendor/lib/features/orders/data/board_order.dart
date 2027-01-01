import 'order_stage.dart';

abstract interface class BoardOrder {
  String get id;

  String get locationName;

  OrderStage? get stage;

  DateTime get receivedAt;

  DateTime get neededAt;

  DateTime? get respondBy;
}
