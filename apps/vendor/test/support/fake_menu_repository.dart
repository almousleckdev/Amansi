import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/menu/data/dish.dart';
import 'package:vendor_app/features/menu/data/dish_choice.dart';
import 'package:vendor_app/features/menu/data/dish_details.dart';
import 'package:vendor_app/features/menu/data/dish_photo.dart';
import 'package:vendor_app/features/menu/data/menu_repository.dart';
import 'package:vendor_app/features/menu/data/menu_section.dart';
import 'package:vendor_app/features/menu/data/restaurant_menu.dart';

import 'test_menu.dart';

class FakeMenuRepository implements MenuRepository {
  List<Dish> dishes = [
    testDish('Yassa', choices: [testChoice()]),
    testDish('Bissap', price: 500, available: false),
    testDish('Mafé', price: 2500),
  ];
  List<MenuSection> sections = [
    testSection('Plats', dishes: {'yassa', 'mafé'}),
    testSection('Boissons', order: 1, dishes: {'bissap'}),
  ];
  final Map<String, ApiException> failures = {};
  Completer<void>? fetchGate;
  int fetches = 0;
  final List<String> changes = [];
  final List<DishDetails> savedDetails = [];
  final List<DishChoice> savedChoices = [];

  void _record(String action, String target) {
    if (failures[action] case final failure?) throw failure;
    changes.add('$action $target');
  }

  void _replace(String dishId, Dish Function(Dish dish) change) =>
      dishes = [for (final dish in dishes) dish.id == dishId ? change(dish) : dish];

  @override
  Future<RestaurantMenu> fetch() async {
    fetches++;
    if (failures['fetch'] case final failure?) throw failure;
    final menu = RestaurantMenu(dishes: dishes, sections: sections, categories: await categories());
    await fetchGate?.future;
    return menu;
  }

  @override
  Future<List<MenuCategory>> categories() async => const [
    MenuCategory(id: 'meals', name: 'Plats cuisinés'),
    MenuCategory(id: 'drinks', name: 'Jus'),
  ];

  @override
  Future<void> setAvailable(String dishId, {required bool available}) async {
    _record(available ? 'activate' : 'deactivate', dishId);
    _replace(dishId, (dish) => dish.withAvailability(available: available));
  }

  @override
  Future<Dish> create(DishDetails details) async {
    _record('create', details.name);
    savedDetails.add(details);
    final dish = Dish(id: details.name.toLowerCase(), details: details);
    dishes = [...dishes, dish];
    return dish;
  }

  @override
  Future<void> update(Dish dish, DishDetails details) async {
    _record('update', dish.id);
    savedDetails.add(details);
    _replace(dish.id, (dish) => dish.withDetails(details));
  }

  @override
  Future<DishPhoto> addPhoto(String dishId, String path) async {
    _record('addPhoto', dishId);
    return DishPhoto(id: path, url: 'https://photos.example/$dishId.jpg');
  }

  @override
  Future<void> removePhoto(String dishId, String photoId) async => _record('removePhoto', photoId);

  @override
  Future<void> saveChoice(String dishId, DishChoice choice) async {
    _record('saveChoice', dishId);
    savedChoices.add(choice);
  }

  @override
  Future<void> removeChoice(String dishId, String choiceId) async => _record('removeChoice', choiceId);

  @override
  Future<void> addToSection(String sectionId, String dishId) async => _record('join', sectionId);

  @override
  Future<void> removeFromSection(String sectionId, String dishId) async => _record('leave', sectionId);
}
