import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class OrderDelivery {
  const OrderDelivery({
    required this.id,
    required this.orderId,
    required this.orderReference,
    required this.status,
    required this.riderFirstName,
    required this.landmark,
    required this.neighborhood,
    required this.distanceMeters,
    required this.createdAt,
  });

  factory OrderDelivery.fromJson(Map<String, dynamic> json) => OrderDelivery(
    id: json['deliveryId'] as String,
    orderId: json['orderId'] as String,
    orderReference: json['orderReference'] as String,
    status: DeliveryStatus.parse(json['status'] as String),
    riderFirstName: json['driverFirstName'] as String?,
    landmark: json['dropoffLandmark'] as String,
    neighborhood: json['dropoffNeighborhood'] as String?,
    distanceMeters: (json['distanceMeters'] as num).toInt(),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String orderId;
  final String orderReference;
  final DeliveryStatus status;
  final String? riderFirstName;
  final String landmark;
  final String? neighborhood;
  final int distanceMeters;
  final DateTime createdAt;

  String get destination => [landmark, ?neighborhood].join(', ');
}
