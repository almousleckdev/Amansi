class ChatUploadedImage {
  const ChatUploadedImage({required this.imageId, required this.url});

  factory ChatUploadedImage.fromJson(Map<String, dynamic> json) =>
      ChatUploadedImage(imageId: json['imageId'] as String, url: json['url'] as String);

  final String imageId;
  final String url;
}
