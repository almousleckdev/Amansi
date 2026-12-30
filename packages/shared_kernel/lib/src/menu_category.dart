class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  factory MenuCategory.fromJson(Map<String, dynamic> json) =>
      MenuCategory(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}
