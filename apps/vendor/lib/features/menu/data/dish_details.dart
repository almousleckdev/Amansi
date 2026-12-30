import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class DishDetails {
  const DishDetails({required this.name, required this.description, required this.price, required this.categoryId});

  final String name;
  final String? description;
  final MoneyDto price;
  final String categoryId;
}
