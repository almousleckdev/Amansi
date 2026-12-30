class MenuSection {
  const MenuSection({required this.id, required this.name, required this.displayOrder, required this.dishIds});

  factory MenuSection.fromJson(Map<String, dynamic> json) => MenuSection(
    id: json['id'] as String,
    name: json['name'] as String,
    displayOrder: json['displayOrder'] as int,
    dishIds: (json['productIds'] as List<dynamic>).cast<String>().toSet(),
  );

  final String id;
  final String name;
  final int displayOrder;
  final Set<String> dishIds;
}
