import '../../reviews/data/review_dtos.dart';

class DayHoursDto {
  const DayHoursDto({required this.weekday, required this.opensAt, required this.closesAt});

  factory DayHoursDto.fromJson(Map<String, dynamic> json) => DayHoursDto(
        weekday: _weekdays[json['day'] as String]!,
        opensAt: _clock(json['opensAt'] as String),
        closesAt: _clock(json['closesAt'] as String),
      );

  static const _weekdays = {
    'MONDAY': DateTime.monday,
    'TUESDAY': DateTime.tuesday,
    'WEDNESDAY': DateTime.wednesday,
    'THURSDAY': DateTime.thursday,
    'FRIDAY': DateTime.friday,
    'SATURDAY': DateTime.saturday,
    'SUNDAY': DateTime.sunday,
  };

  static String _clock(String time) => time.substring(0, 5);

  final int weekday;
  final String opensAt;
  final String closesAt;
}

class StorefrontLocationDto {
  const StorefrontLocationDto({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    this.openingHours = const [],
    required this.businessDisplayName,
    this.businessLogoUrl,
    this.businessCoverImageUrl,
    this.rating,
    this.acceptsBookings = false,
    required this.availability,
    this.nextOpensAt,
    this.distanceMeters,
    required this.canOrder,
    this.cannotOrderReason,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final List<DayHoursDto> openingHours;
  final String businessDisplayName;
  final String? businessLogoUrl;
  final String? businessCoverImageUrl;
  final RatingSummaryDto? rating;
  final bool acceptsBookings;
  final String availability;
  final DateTime? nextOpensAt;
  final double? distanceMeters;
  final bool canOrder;
  final String? cannotOrderReason;

  factory StorefrontLocationDto.fromJson(Map<String, dynamic> json) {
    final business = json['business'] as Map<String, dynamic>;
    return StorefrontLocationDto(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phoneNumber: json['phoneNumber'] as String,
      openingHours: (json['openingHours'] as List)
          .map((hours) => DayHoursDto.fromJson(hours as Map<String, dynamic>))
          .toList(),
      businessDisplayName: business['displayName'] as String,
      businessLogoUrl: business['logoUrl'] as String?,
      businessCoverImageUrl: business['coverImageUrl'] as String?,
      rating: json['rating'] == null ? null : RatingSummaryDto.fromJson(json['rating'] as Map<String, dynamic>),
      availability: json['availability'] as String,
      nextOpensAt: json['nextOpensAt'] != null
          ? DateTime.parse(json['nextOpensAt'] as String)
          : null,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      acceptsBookings: json['acceptsBookings'] as bool? ?? false,
      canOrder: json['canOrder'] as bool,
      cannotOrderReason: json['cannotOrderReason'] as String?,
    );
  }
}
