import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'dropoff_dto.dart';
import 'leg_dto.dart';
import 'pickup_dto.dart';

class OfferDto {
  const OfferDto({
    required this.id,
    required this.expiresAt,
    required this.deliveryId,
    required this.orderReference,
    required this.pickup,
    required this.dropoff,
    required this.itemCount,
    required this.deliveryFee,
    required this.driverEarning,
    required this.toPickup,
    required this.delivery,
  });

  factory OfferDto.fromJson(Map<String, dynamic> json) => OfferDto(
    id: json['id'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
    deliveryId: json['deliveryId'] as String,
    orderReference: json['orderReference'] as String,
    pickup: PickupDto.fromJson(json['pickup'] as Map<String, dynamic>),
    dropoff: DropoffDto.fromJson(json['dropoff'] as Map<String, dynamic>),
    itemCount: (json['itemCount'] as num).toInt(),
    deliveryFee: MoneyDto.fromJson(json['deliveryFee'] as Map<String, dynamic>),
    driverEarning: MoneyDto.fromJson(json['driverEarning'] as Map<String, dynamic>),
    toPickup: LegDto.fromJson(json['toPickup'] as Map<String, dynamic>),
    delivery: LegDto.fromJson(json['delivery'] as Map<String, dynamic>),
  );

  final String id;
  final DateTime expiresAt;
  final String deliveryId;
  final String orderReference;
  final PickupDto pickup;
  final DropoffDto dropoff;
  final int itemCount;
  final MoneyDto deliveryFee;
  final MoneyDto driverEarning;
  final LegDto toPickup;
  final LegDto delivery;

  Duration remainingAt(DateTime now) {
    final remaining = expiresAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }
}
