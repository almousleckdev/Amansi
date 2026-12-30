import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'dish_choice.dart';
import 'dish_details.dart';
import 'dish_photo.dart';

class Dish {
  const Dish({
    required this.id,
    required this.details,
    this.available = true,
    this.photos = const [],
    this.choices = const [],
  });

  factory Dish.fromJson(Map<String, dynamic> json) => Dish(
    id: json['id'] as String,
    details: DishDetails(
      name: json['name'] as String,
      description: json['description'] as String?,
      price: MoneyDto.fromJson(json['basePrice'] as Map<String, dynamic>),
      categoryId: json['categoryId'] as String,
    ),
    available: json['status'] == 'ACTIVE',
    photos: [for (final photo in json['images'] as List<dynamic>) DishPhoto.fromJson(photo as Map<String, dynamic>)],
    choices: [
      for (final choice in json['optionGroups'] as List<dynamic>) DishChoice.fromJson(choice as Map<String, dynamic>),
    ],
  );

  static const maximumPhotos = 6;

  final String id;
  final DishDetails details;
  final bool available;
  final List<DishPhoto> photos;
  final List<DishChoice> choices;

  String get name => details.name;

  MoneyDto get price => details.price;

  Dish withAvailability({required bool available}) =>
      Dish(id: id, details: details, available: available, photos: photos, choices: choices);

  Dish withDetails(DishDetails details) =>
      Dish(id: id, details: details, available: available, photos: photos, choices: choices);
}
