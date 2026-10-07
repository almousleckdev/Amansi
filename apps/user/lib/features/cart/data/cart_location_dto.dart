
class CartLocationDto {
  const CartLocationDto({required this.id, required this.name, required this.businessDisplayName});

  factory CartLocationDto.fromJson(Map<String, dynamic> json) => CartLocationDto(
        id: json['id'] as String,
        name: json['name'] as String,
        businessDisplayName: json['businessDisplayName'] as String,
      );

  final String id;
  final String name;
  final String businessDisplayName;
}
