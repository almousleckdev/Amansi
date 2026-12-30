import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'history_outcome.dart';
import 'leg_dto.dart';

class HistoryEntryDto {
  const HistoryEntryDto({
    required this.deliveryId,
    required this.orderReference,
    required this.outcome,
    required this.releaseReason,
    required this.pickupName,
    required this.dropoffLandmark,
    required this.itemCount,
    required this.driverEarning,
    required this.delivery,
    required this.assignedAt,
    required this.endedAt,
  });

  factory HistoryEntryDto.fromJson(Map<String, dynamic> json) => HistoryEntryDto(
    deliveryId: json['deliveryId'] as String,
    orderReference: json['orderReference'] as String,
    outcome: HistoryOutcome.parse(json['outcome'] as String),
    releaseReason: json['releaseReason'] as String?,
    pickupName: json['pickupName'] as String,
    dropoffLandmark: json['dropoffLandmark'] as String,
    itemCount: (json['itemCount'] as num).toInt(),
    driverEarning: MoneyDto.fromJson(json['driverEarning'] as Map<String, dynamic>),
    delivery: LegDto.fromJson(json['delivery'] as Map<String, dynamic>),
    assignedAt: DateTime.parse(json['assignedAt'] as String),
    endedAt: json['endedAt'] == null ? null : DateTime.parse(json['endedAt'] as String),
  );

  final String deliveryId;
  final String orderReference;
  final HistoryOutcome outcome;
  final String? releaseReason;
  final String pickupName;
  final String dropoffLandmark;
  final int itemCount;
  final MoneyDto driverEarning;
  final LegDto delivery;
  final DateTime assignedAt;
  final DateTime? endedAt;
}
