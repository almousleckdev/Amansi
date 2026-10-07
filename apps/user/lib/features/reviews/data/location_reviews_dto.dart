import 'rating_summary_dto.dart';
import 'review_dto.dart';

class LocationReviewsDto {
  const LocationReviewsDto({required this.summary, required this.items, required this.total});

  factory LocationReviewsDto.fromJson(Map<String, dynamic> json) {
    final page = json['reviews'] as Map<String, dynamic>;
    return LocationReviewsDto(
      summary: RatingSummaryDto.fromJson(json['summary'] as Map<String, dynamic>),
      items: (page['items'] as List).map((item) => ReviewDto.fromJson(item as Map<String, dynamic>)).toList(),
      total: (page['total'] as num).toInt(),
    );
  }

  final RatingSummaryDto summary;
  final List<ReviewDto> items;
  final int total;
}
