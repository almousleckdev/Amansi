import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'arrival_window_dto.dart';
import 'tracking_driver_dto.dart';
import 'travel_leg_dto.dart';

class TrackingDto {
  const TrackingDto({
    required this.id,
    required this.status,
    this.deliveryCode,
    this.driver,
    this.driverPosition,
    this.remaining,
    this.arrival,
    this.route = const [],
  });

  factory TrackingDto.fromJson(Map<String, dynamic> json) => TrackingDto(
    id: json['id'] as String,
    status: DeliveryStatus.parse(json['status'] as String),
    deliveryCode: json['deliveryCode'] as String?,
    driver: _optional(json['driver'], TrackingDriverDto.fromJson),
    driverPosition: _optional(json['driverPosition'], GeoPositionDto.fromJson),
    remaining: _optional(json['remaining'], TravelLegDto.fromJson),
    arrival: _optional(json['arrival'], ArrivalWindowDto.fromJson),
    route: [
      for (final point in (json['route'] as List<dynamic>? ?? const []))
        GeoPositionDto.fromJson(point as Map<String, dynamic>),
    ],
  );

  final String id;
  final DeliveryStatus status;
  final String? deliveryCode;
  final TrackingDriverDto? driver;
  final GeoPositionDto? driverPosition;
  final TravelLegDto? remaining;
  final ArrivalWindowDto? arrival;
  final List<GeoPositionDto> route;

  TrackingDto withDriverPosition(GeoPositionDto position) => TrackingDto(
    id: id,
    status: status,
    deliveryCode: deliveryCode,
    driver: driver,
    driverPosition: position,
    remaining: remaining,
    arrival: arrival,
    route: route,
  );

  static T? _optional<T>(Object? json, T Function(Map<String, dynamic>) parse) =>
      json == null ? null : parse(json as Map<String, dynamic>);
}
