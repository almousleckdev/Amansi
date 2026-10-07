class ReviewReplyDto {
  const ReviewReplyDto({required this.body, required this.repliedAt});

  factory ReviewReplyDto.fromJson(Map<String, dynamic> json) => ReviewReplyDto(
        body: json['body'] as String,
        repliedAt: DateTime.parse(json['repliedAt'] as String),
      );

  final String body;
  final DateTime repliedAt;
}
