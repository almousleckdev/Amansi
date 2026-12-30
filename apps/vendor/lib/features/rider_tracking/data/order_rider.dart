import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class OrderRider {
  const OrderRider({
    required this.deliveryId,
    required this.status,
    required this.restaurant,
    this.firstName,
    this.position,
  });

  factory OrderRider.fromJson(Map<String, dynamic> json) {
    final position = json['riderPosition'] as Map<String, dynamic>?;
    return OrderRider(
      deliveryId: json['deliveryId'] as String,
      status: DeliveryStatus.parse(json['status'] as String),
      restaurant: GeoPositionDto.fromJson(json['restaurant'] as Map<String, dynamic>),
      firstName: json['driverFirstName'] as String?,
      position: position == null ? null : GeoPositionDto.fromJson(position),
    );
  }

  final String deliveryId;
  final DeliveryStatus status;
  final GeoPositionDto restaurant;
  final String? firstName;
  final GeoPositionDto? position;
}
