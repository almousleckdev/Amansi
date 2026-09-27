import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/category_repository.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';

class FakeCategoryRepository implements CategoryRepository {
  List<CategoryDto> categories = [];
  Exception? listError;

  @override
  Future<List<CategoryDto>> listCuisineCategories() async {
    if (listError != null) throw listError!;
    return categories;
  }
}

class FakeStorefrontRepository implements StorefrontRepository {
  List<StorefrontLocationDto> locations = [];
  Exception? listError;
  double? lastLatitude;
  double? lastLongitude;

  @override
  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude}) async {
    lastLatitude = latitude;
    lastLongitude = longitude;
    if (listError != null) throw listError!;
    return locations;
  }
}
