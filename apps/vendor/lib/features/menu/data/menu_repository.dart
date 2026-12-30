import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'dish.dart';
import 'dish_choice.dart';
import 'dish_details.dart';
import 'dish_photo.dart';
import 'restaurant_menu.dart';

abstract interface class MenuRepository {
  Future<RestaurantMenu> fetch();

  Future<List<MenuCategory>> categories();

  Future<void> setAvailable(String dishId, {required bool available});

  Future<Dish> create(DishDetails details);

  Future<void> update(Dish dish, DishDetails details);

  Future<DishPhoto> addPhoto(String dishId, String path);

  Future<void> removePhoto(String dishId, String photoId);

  Future<void> saveChoice(String dishId, DishChoice choice);

  Future<void> removeChoice(String dishId, String choiceId);

  Future<void> addToSection(String sectionId, String dishId);

  Future<void> removeFromSection(String sectionId, String dishId);
}
