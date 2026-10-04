enum ReviewFilter {
  all('ALL'),
  recent('RECENT'),
  positive('POSITIVE'),
  negative('NEGATIVE');

  const ReviewFilter(this.apiValue);

  final String apiValue;
}

class RatingSummaryDto {
  const RatingSummaryDto({required this.average, required this.count, this.distribution = const {}});

  factory RatingSummaryDto.fromJson(Map<String, dynamic> json) => RatingSummaryDto(
        average: (json['average'] as num).toDouble(),
        count: (json['count'] as num).toInt(),
        distribution: {
          for (final entry in ((json['distribution'] as Map?) ?? const {}).entries)
            int.parse(entry.key.toString()): (entry.value as num).toInt(),
        },
      );

  final double average;
  final int count;
  final Map<int, int> distribution;

  int countFor(int stars) => distribution[stars] ?? 0;

  double shareOf(int stars) => count == 0 ? 0 : countFor(stars) / count;
}

class ReviewDto {
  const ReviewDto({
    required this.id,
    required this.reviewerName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) => ReviewDto(
        id: json['id'] as String,
        reviewerName: json['reviewerName'] as String,
        rating: (json['rating'] as num).toInt(),
        comment: json['comment'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  final String id;
  final String reviewerName;
  final int rating;
  final String? comment;
  final DateTime createdAt;
}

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
