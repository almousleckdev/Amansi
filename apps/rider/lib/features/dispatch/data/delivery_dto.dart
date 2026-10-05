import '../../../core/money/money_dto.dart';
import 'delivery_status.dart';
import 'dropoff_dto.dart';
import 'leg_dto.dart';
import 'pickup_dto.dart';

class DeliveryDto {
  const DeliveryDto({
    required this.id,
    required this.orderReference,
    required this.status,
    required this.itemCount,
    required this.pickup,
    required this.dropoff,
    required this.deliveryFee,
    required this.driverEarning,
    required this.remaining,
    required this.delivery,
    required this.reachedAt,
  });

  factory DeliveryDto.fromJson(Map<String, dynamic> json) => DeliveryDto(
    id: json['id'] as String,
    orderReference: json['orderReference'] as String,
    status: DeliveryStatus.parse(json['status'] as String),
    itemCount: (json['itemCount'] as num).toInt(),
    pickup: PickupDto.fromJson(json['pickup'] as Map<String, dynamic>),
    dropoff: DropoffDto.fromJson(json['dropoff'] as Map<String, dynamic>),
    deliveryFee: MoneyDto.fromJson(json['deliveryFee'] as Map<String, dynamic>),
    driverEarning: MoneyDto.fromJson(json['driverEarning'] as Map<String, dynamic>),
    remaining: LegDto.fromJsonOrNull(json['remaining']),
    delivery: LegDto.fromJson(json['delivery'] as Map<String, dynamic>),
    reachedAt: {
      for (final entry in (json['reachedAt'] as Map<String, dynamic>).entries)
        DeliveryStatus.parse(entry.key): DateTime.parse(entry.value as String),
    },
  );

  final String id;
  final String orderReference;
  final DeliveryStatus status;
  final int itemCount;
  final PickupDto pickup;
  final DropoffDto dropoff;
  final MoneyDto deliveryFee;
  final MoneyDto driverEarning;
  final LegDto? remaining;
  final LegDto delivery;
  final Map<DeliveryStatus, DateTime> reachedAt;

  DateTime? get assignedAt => reachedAt[DeliveryStatus.assigned];
}
