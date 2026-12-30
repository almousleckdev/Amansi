import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class PreviewProductDto {
  const PreviewProductDto({required this.id, required this.name, required this.price, required this.imageUrl});

  factory PreviewProductDto.fromJson(Map<String, dynamic> json) => PreviewProductDto(
    id: json['id'] as String,
    name: json['name'] as String,
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
    imageUrl: json['imageUrl'] as String,
  );

  final String id;
  final String name;
  final MoneyDto price;
  final String imageUrl;
}
