import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:dio/dio.dart';

import 'dish.dart';
import 'dish_choice.dart';
import 'dish_details.dart';
import 'dish_photo.dart';
import 'menu_repository.dart';
import 'menu_section.dart';
import 'restaurant_menu.dart';

class ApiMenuRepository implements MenuRepository {
  const ApiMenuRepository(this._client);

  static final _dishes = '${ApiActor.vendor.apiRoot}/catalog/products';
  static final _sections = '${ApiActor.vendor.apiRoot}/catalog/menu-groups';

  final ApiClient _client;

  @override
  Future<RestaurantMenu> fetch() async {
    final dishes = _list(_dishes, Dish.fromJson);
    final sections = _list(_sections, MenuSection.fromJson);
    final known = categories();
    await Future.wait([dishes, sections, known]);
    return RestaurantMenu(dishes: await dishes, sections: await sections, categories: await known);
  }

  @override
  Future<List<MenuCategory>> categories() => _list('/api/v1/product-categories', MenuCategory.fromJson);

  Future<List<T>> _list<T>(String path, T Function(Map<String, dynamic> json) read) async {
    final response = await _client.get(path);
    return [for (final item in response.data as List<dynamic>) read(item as Map<String, dynamic>)];
  }

  @override
  Future<void> setAvailable(String dishId, {required bool available}) =>
      _client.post('$_dishes/$dishId/${available ? 'activate' : 'deactivate'}');

  @override
  Future<Dish> create(DishDetails details) async {
    final response = await _client.post(
      _dishes,
      data: {
        'categoryId': details.categoryId,
        'name': details.name,
        'description': details.description,
        'basePrice': _money(details.price),
      },
    );
    return Dish.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> update(Dish dish, DishDetails details) async {
    final root = '$_dishes/${dish.id}';
    final before = dish.details;
    if (details.name != before.name) await _client.put('$root/name', data: {'name': details.name});
    if (details.description != before.description) {
      await _client.put('$root/description', data: {'description': details.description});
    }
    if (details.price != before.price) await _client.put('$root/price', data: {'price': _money(details.price)});
    if (details.categoryId != before.categoryId) {
      await _client.put('$root/category', data: {'categoryId': details.categoryId});
    }
  }

  @override
  Future<DishPhoto> addPhoto(String dishId, String path) async {
    final form = FormData.fromMap({'image': await MultipartFile.fromFile(path)});
    final response = await _client.post('$_dishes/$dishId/images', data: form);
    return DishPhoto.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> removePhoto(String dishId, String photoId) => _client.delete('$_dishes/$dishId/images/$photoId');

  @override
  Future<void> saveChoice(String dishId, DishChoice choice) {
    final root = '$_dishes/$dishId/option-groups';
    final data = {
      'name': choice.name,
      'required': choice.required,
      'minSelections': choice.minimum,
      'maxSelections': choice.maximum,
      'displayOrder': choice.displayOrder,
      'options': [
        for (final (index, option) in choice.options.indexed)
          {'name': option.name, 'priceDelta': _money(option.extraPrice), 'displayOrder': index},
      ],
    };
    final id = choice.id;
    return id == null ? _client.post(root, data: data) : _client.put('$root/$id', data: data);
  }

  @override
  Future<void> removeChoice(String dishId, String choiceId) =>
      _client.delete('$_dishes/$dishId/option-groups/$choiceId');

  @override
  Future<void> addToSection(String sectionId, String dishId) => _client.post('$_sections/$sectionId/products/$dishId');

  @override
  Future<void> removeFromSection(String sectionId, String dishId) =>
      _client.delete('$_sections/$sectionId/products/$dishId');

  Map<String, dynamic> _money(MoneyDto money) => {
    'amountMinorUnits': money.amountMinorUnits,
    'currency': money.currency,
  };
}
