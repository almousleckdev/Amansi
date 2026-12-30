class DishPhoto {
  const DishPhoto({required this.id, required this.url});

  factory DishPhoto.fromJson(Map<String, dynamic> json) =>
      DishPhoto(id: json['id'] as String, url: json['url'] as String);

  final String id;
  final String url;
}
