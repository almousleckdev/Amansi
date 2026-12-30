import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/orders/data/arrival_window_dto.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/geo_position_dto.dart';
import 'package:user_app/features/orders/data/order_status.dart';
import 'package:user_app/features/orders/data/order_dto.dart';
import 'package:user_app/features/orders/data/order_business_dto.dart';
import 'package:user_app/features/orders/data/order_location_dto.dart';
import 'package:user_app/features/orders/data/order_delivery_dto.dart';
import 'package:user_app/features/orders/data/order_line_dto.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';
import 'package:user_app/features/orders/data/tracking_driver_dto.dart';
import 'package:user_app/features/orders/data/travel_leg_dto.dart';

MoneyDto _xof(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

OrderDto buildTrackedOrder({
  String id = 'order-1',
  OrderStatus status = OrderStatus.preparing,
  DateTime? deliveredAt,
  String? restaurantPhone = '+22370000009',
  List<OrderLineDto>? lines,
  ArrivalWindowDto? estimatedArrival,
  DateTime? expediteRequestedAt,
  DateTime? paidAt,
}) => OrderDto(
  id: id,
  reference: 'AMS-0001',
  status: status,
  business: const OrderBusinessDto(id: 'b-1', displayName: 'Chez Fatou'),
  location: OrderLocationDto(
    id: 'loc-1',
    name: 'ACI 2000',
    latitude: 12.65,
    longitude: -8.01,
    phoneNumber: restaurantPhone,
  ),
  delivery: const OrderDeliveryDto(
    latitude: 12.64,
    longitude: -8.0,
    landmark: 'blue gate',
    distanceMeters: 3000,
    recipientName: 'Awa',
    recipientPhone: '+22370000001',
  ),
  lines:
      lines ??
      [
        OrderLineDto(
          id: 'l-1',
          productId: 'p-1',
          productName: 'Cheeseburger',
          options: const ['Large'],
          optionIds: const ['o-1'],
          quantity: 2,
          unitPrice: _xof(2500),
          lineTotal: _xof(5000),
        ),
      ],
  subtotal: _xof(5000),
  deliveryFee: _xof(800),
  serviceFee: _xof(750),
  total: _xof(6550),
  placedAt: DateTime.utc(2026, 10, 5, 12),
  deliveredAt: deliveredAt,
  estimatedArrival: estimatedArrival,
  expediteRequestedAt: expediteRequestedAt,
  paidAt: paidAt,
);

TrackingDto buildTracking({
  String id = 'delivery-1',
  DeliveryStatus status = DeliveryStatus.assigned,
  String? code = '4821',
  bool withArrival = true,
  GeoPositionDto riderPosition = const GeoPositionDto(latitude: 12.66, longitude: -8.02),
  List<GeoPositionDto> route = const [],
}) => TrackingDto(
  id: id,
  status: status,
  deliveryCode: code,
  driver: const TrackingDriverDto(
    name: 'Moussa Diarra',
    phoneNumber: '+22370000042',
    vehicleType: 'MOTORCYCLE',
    plateNumber: 'AB-123',
  ),
  driverPosition: riderPosition,
  route: route,
  remaining: const TravelLegDto(distanceMeters: 1400, minutes: 6),
  arrival: withArrival
      ? ArrivalWindowDto(earliest: DateTime.utc(2026, 10, 5, 12, 29), latest: DateTime.utc(2026, 10, 5, 12, 44))
      : null,
);
