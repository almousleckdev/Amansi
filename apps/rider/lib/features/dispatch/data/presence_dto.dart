import 'driver_availability.dart';
import 'position_dto.dart';

class PresenceDto {
  const PresenceDto({required this.availability, required this.reachable, required this.position});

  factory PresenceDto.fromJson(Map<String, dynamic> json) => PresenceDto(
    availability: DriverAvailability.parse(json['availability'] as String),
    reachable: json['reachable'] as bool,
    position: PositionDto.fromJsonOrNull(json['position']),
  );

  final DriverAvailability availability;
  final bool reachable;
  final PositionDto? position;

  bool get isOnline => availability.isOnline;

  bool get isAvailableForOffers => availability == DriverAvailability.onlineAvailable && reachable;
}
