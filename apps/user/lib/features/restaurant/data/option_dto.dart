import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class OptionDto {
  const OptionDto({required this.id, required this.name, required this.priceDelta});

  factory OptionDto.fromJson(Map<String, dynamic> json) => OptionDto(
    id: json['id'] as String,
    name: json['name'] as String,
    priceDelta: MoneyDto.fromJson(json['priceDelta'] as Map<String, dynamic>),
  );

  final String id;
  final String name;
  final MoneyDto priceDelta;
}
