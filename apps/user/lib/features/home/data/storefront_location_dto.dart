import 'package:amansi_reviews/amansi_reviews.dart';
import '../../../core/json/json_list_reader.dart';
import 'day_hours_dto.dart';
import 'preview_product_dto.dart';

class StorefrontLocationDto {
  const StorefrontLocationDto({
    required this.id,
    required this.businessId,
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
    this.previewProducts = const [],
    this.newSince,
  });

  final String id;
  final String businessId;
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
  final List<PreviewProductDto> previewProducts;
  final DateTime? newSince;

  factory StorefrontLocationDto.fromJson(Map<String, dynamic> json) {
    final business = json['business'] as Map<String, dynamic>;
    return StorefrontLocationDto(
      id: json['id'] as String,
      businessId: business['id'] as String,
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
      nextOpensAt: json['nextOpensAt'] != null ? DateTime.parse(json['nextOpensAt'] as String) : null,
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
      acceptsBookings: json['acceptsBookings'] as bool? ?? false,
      canOrder: json['canOrder'] as bool,
      cannotOrderReason: json['cannotOrderReason'] as String?,
      previewProducts: json['previewProducts'] == null
          ? const []
          : readObjectList(json['previewProducts'], PreviewProductDto.fromJson),
      newSince: json['newSince'] == null ? null : DateTime.parse(json['newSince'] as String),
    );
  }
}
