import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DishOption {
  const DishOption({required this.name, required this.extraPrice});

  factory DishOption.fromJson(Map<String, dynamic> json) => DishOption(
    name: json['name'] as String,
    extraPrice: MoneyDto.fromJson(json['priceDelta'] as Map<String, dynamic>),
  );

  final String name;
  final MoneyDto extraPrice;
}
