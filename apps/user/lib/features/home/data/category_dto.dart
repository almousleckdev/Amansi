class CategoryDto {
  const CategoryDto({required this.id, required this.name, required this.slug, this.iconUrl});

  final String id;
  final String name;
  final String slug;
  final String? iconUrl;

  factory CategoryDto.fromJson(Map<String, dynamic> json) => CategoryDto(
        id: json['id'] as String,
        name: json['name'] as String,
        slug: json['slug'] as String,
        iconUrl: json['iconUrl'] as String?,
      );
}
