import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/menu/data/dish.dart';
import 'package:vendor_app/features/menu/data/dish_choice.dart';
import 'package:vendor_app/features/menu/data/dish_details.dart';
import 'package:vendor_app/features/menu/data/dish_option.dart';
import 'package:vendor_app/features/menu/data/dish_photo.dart';
import 'package:vendor_app/features/menu/data/menu_section.dart';

MoneyDto cfa(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

Dish testDish(
  String name, {
  int price = 3000,
  bool available = true,
  String category = 'meals',
  List<DishPhoto> photos = const [],
  List<DishChoice> choices = const [],
}) => Dish(
  id: name.toLowerCase(),
  details: DishDetails(name: name, description: null, price: cfa(price), categoryId: category),
  available: available,
  photos: photos,
  choices: choices,
);

DishChoice testChoice({
  String? id = 'side',
  bool required = true,
  int minimum = 1,
  int maximum = 1,
  int displayOrder = 0,
  List<String> options = const ['Riz', 'Alloco'],
}) => DishChoice(
  id: id,
  name: 'Accompagnement',
  required: required,
  minimum: minimum,
  maximum: maximum,
  displayOrder: displayOrder,
  options: [for (final option in options) DishOption(name: option, extraPrice: cfa(0))],
);

MenuSection testSection(String name, {int order = 0, Set<String> dishes = const {}}) =>
    MenuSection(id: name.toLowerCase(), name: name, displayOrder: order, dishIds: dishes);
