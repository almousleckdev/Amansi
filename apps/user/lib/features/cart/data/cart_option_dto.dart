
class CartOptionDto {
  const CartOptionDto({required this.id, this.name});

  factory CartOptionDto.fromJson(Map<String, dynamic> json) =>
      CartOptionDto(id: json['id'] as String, name: json['name'] as String?);

  final String id;
  final String? name;
}
