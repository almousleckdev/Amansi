import 'business_type.dart';

class BusinessCategory {
  const BusinessCategory({
    required this.id,
    required this.name,
    this.businessTypes = const [],
    this.children = const [],
  });

  factory BusinessCategory.fromJson(Map<String, dynamic> json) => BusinessCategory(
    id: json['id'] as String,
    name: json['name'] as String,
    businessTypes: (json['businessTypes'] as List<dynamic>).cast<String>(),
    children: [
      for (final child in json['children'] as List<dynamic>) BusinessCategory.fromJson(child as Map<String, dynamic>),
    ],
  );

  final String id;
  final String name;
  final List<String> businessTypes;
  final List<BusinessCategory> children;

  bool suits(BusinessType type) => businessTypes.contains(type.code);

  List<BusinessCategory> get descendants => [
    for (final child in children) ...[child, ...child.descendants],
  ];
}
