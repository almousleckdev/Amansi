class OrderReviewSubmission {
  const OrderReviewSubmission({
    required this.rating,
    this.comment,
    this.driverRating,
    this.driverComment,
    this.photoPaths = const [],
  });

  final int rating;
  final String? comment;
  final int? driverRating;
  final String? driverComment;
  final List<String> photoPaths;

  Map<String, dynamic> toJson({List<String> imageUrls = const []}) => {
    'rating': rating,
    'comment': comment,
    'driverRating': driverRating,
    'driverComment': driverComment,
    'imageUrls': imageUrls,
  };
}
