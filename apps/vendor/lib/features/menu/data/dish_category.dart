class DishCategory {
  const DishCategory({required this.id, required this.name});

  factory DishCategory.fromJson(Map<String, dynamic> json) =>
      DishCategory(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}
