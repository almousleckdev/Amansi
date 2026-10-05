import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/category_repository.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';
import 'package:user_app/features/restaurant/data/restaurant_menu_dto.dart';

class FakeCategoryRepository implements CategoryRepository {
  List<CategoryDto> categories = [];
  Map<String, List<CategoryDto>> categoriesByKind = const {};
  Exception? listError;

  @override
  Future<List<CategoryDto>> listCuisineCategories() => listByKind('CUISINE');

  @override
  Future<List<CategoryDto>> listByKind(String kind) async {
    if (listError != null) throw listError!;
    if (kind == 'CUISINE' && categoriesByKind.isEmpty) return categories;
    return categoriesByKind[kind] ?? const [];
  }
}

class FakeStorefrontRepository implements StorefrontRepository {
  List<StorefrontLocationDto> locations = [];
  Exception? listError;
  double? lastLatitude;
  double? lastLongitude;
  int listCalls = 0;
  int menuCalls = 0;

  @override
  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude}) async {
    listCalls++;
    lastLatitude = latitude;
    lastLongitude = longitude;
    if (listError != null) throw listError!;
    return locations;
  }

  RestaurantMenuDto? menu;
  Exception? menuError;
  String? lastMenuLocationId;

  @override
  Future<RestaurantMenuDto> fetchMenu(String locationId, {double? latitude, double? longitude}) async {
    menuCalls++;
    lastMenuLocationId = locationId;
    lastLatitude = latitude;
    lastLongitude = longitude;
    if (menuError != null) throw menuError!;
    return menu!;
  }
}
