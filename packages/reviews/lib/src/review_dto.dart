import 'review_kind.dart';
import 'review_reply_dto.dart';
import 'visit_marks.dart';

class ReviewDto {
  const ReviewDto({
    required this.id,
    required this.reviewerName,
    this.reviewerAvatarUrl,
    required this.rating,
    this.kind = ReviewKind.delivery,
    this.marks,
    this.comment,
    this.imageUrls = const [],
    required this.createdAt,
    this.reply,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) => ReviewDto(
    id: json['id'] as String,
    reviewerName: json['reviewerName'] as String,
    reviewerAvatarUrl: json['reviewerAvatarUrl'] as String?,
    rating: (json['rating'] as num).toInt(),
    kind: ReviewKind.parse(json['kind']),
    marks: VisitMarks.maybeFromJson(json['marks']),
    comment: json['comment'] as String?,
    imageUrls: ((json['imageUrls'] as List?) ?? const []).cast<String>(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    reply: json['reply'] == null ? null : ReviewReplyDto.fromJson(json['reply'] as Map<String, dynamic>),
  );

  final String id;
  final String reviewerName;
  final String? reviewerAvatarUrl;
  final int rating;
  final ReviewKind kind;
  final VisitMarks? marks;
  final String? comment;
  final List<String> imageUrls;
  final DateTime createdAt;
  final ReviewReplyDto? reply;

  ReviewDto withReply(ReviewReplyDto reply) => ReviewDto(
    id: id,
    reviewerName: reviewerName,
    reviewerAvatarUrl: reviewerAvatarUrl,
    rating: rating,
    kind: kind,
    marks: marks,
    comment: comment,
    imageUrls: imageUrls,
    createdAt: createdAt,
    reply: reply,
  );
}
