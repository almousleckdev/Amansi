import 'package:amansi_reviews/amansi_reviews.dart';

class OrderReviewDto {
  const OrderReviewDto({
    required this.id,
    this.orderId,
    this.kind = ReviewKind.delivery,
    this.marks,
    required this.rating,
    this.comment,
    this.driverRating,
    this.driverComment,
    this.restaurantName,
    this.restaurantLogoUrl,
    this.driverName,
    this.driverPhotoUrl,
    this.imageUrls = const [],
    this.createdAt,
  });

  factory OrderReviewDto.fromJson(Map<String, dynamic> json) => OrderReviewDto(
    id: json['id'] as String,
    orderId: json['orderId'] as String?,
    kind: ReviewKind.parse(json['kind']),
    marks: VisitMarks.maybeFromJson(json['marks']),
    rating: (json['rating'] as num).toInt(),
    comment: json['comment'] as String?,
    driverRating: (json['driverRating'] as num?)?.toInt(),
    driverComment: json['driverComment'] as String?,
    restaurantName: json['restaurantName'] as String?,
    restaurantLogoUrl: json['restaurantLogoUrl'] as String?,
    driverName: json['driverName'] as String?,
    driverPhotoUrl: json['driverPhotoUrl'] as String?,
    imageUrls: ((json['imageUrls'] as List?) ?? const []).cast<String>(),
    createdAt: json['createdAt'] == null ? null : DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String? orderId;
  final ReviewKind kind;
  final VisitMarks? marks;
  final int rating;
  final String? comment;
  final int? driverRating;
  final String? driverComment;
  final String? restaurantName;
  final String? restaurantLogoUrl;
  final String? driverName;
  final String? driverPhotoUrl;
  final List<String> imageUrls;
  final DateTime? createdAt;
}
