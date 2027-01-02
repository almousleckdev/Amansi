import 'package:amansi_reviews/amansi_reviews.dart';

class OrderReviewSubmission {
  const OrderReviewSubmission({
    required this.rating,
    this.comment,
    this.driverRating,
    this.driverComment,
    this.marks,
    this.photoPaths = const [],
  });

  final int rating;
  final String? comment;
  final int? driverRating;
  final String? driverComment;
  final VisitMarks? marks;
  final List<String> photoPaths;

  Map<String, dynamic> toJson({List<String> imageUrls = const []}) => {
    'rating': rating,
    'comment': comment,
    'imageUrls': imageUrls,
    if (marks case final marks?) ...{
      'foodRating': marks.food,
      'serviceRating': marks.service,
      'atmosphereRating': marks.atmosphere,
    } else ...{
      'driverRating': driverRating,
      'driverComment': driverComment,
    },
  };
}
