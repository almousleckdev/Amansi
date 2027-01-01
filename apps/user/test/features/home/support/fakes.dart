import 'package:amansi_location_picker/amansi_location_picker.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/home/data/category_repository.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/data/storefront_repository.dart';
import 'package:user_app/features/restaurant/data/restaurant_menu_dto.dart';
import 'package:user_app/features/table_visit/data/table_dto.dart';

class FakeLocationService implements LocationService {
  FakeLocationService({
    this.permission = LocationPermissionStatus.denied,
    this.serviceEnabled = true,
    this.position = const LatLng(latitude: 12.6392, longitude: -8.0029),
  });

  LocationPermissionStatus permission;
  bool serviceEnabled;
  LatLng position;
  Exception? positionError;
  Duration positionLatency = Duration.zero;

  @override
  Future<LocationPermissionStatus> checkPermission() async => permission;

  @override
  Future<LocationPermissionStatus> requestPermission() async => permission;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LatLng> currentPosition() async {
    if (positionLatency > Duration.zero) await Future<void>.delayed(positionLatency);
    if (positionError != null) throw positionError!;
    return position;
  }

  @override
  Future<void> openAppSettings() async {}
}

class FakeCategoryRepository implements CategoryRepository {
  List<CategoryDto> categories = [];
  Exception? listError;

  Map<String, List<CategoryDto>> childrenByParent = const {};

  @override
  Future<List<CategoryDto>> listTopLevelCategories() async {
    if (listError != null) throw listError!;
    return categories;
  }

  @override
  Future<List<CategoryDto>> listChildren(String parentId) async => childrenByParent[parentId] ?? const [];
}

class FakeStorefrontRepository implements StorefrontRepository {
  List<StorefrontLocationDto> locations = [];
  Exception? listError;
  double? lastLatitude;
  double? lastLongitude;
  int listCalls = 0;
  int menuCalls = 0;
  final categoryIdsRequested = <String>[];
  Map<String, List<StorefrontLocationDto>> locationsByCategory = const {};

  @override
  Future<List<StorefrontLocationDto>> listNearby({double? latitude, double? longitude, String? categoryId}) async {
    listCalls++;
    lastLatitude = latitude;
    lastLongitude = longitude;
    if (categoryId != null) categoryIdsRequested.add(categoryId);
    if (listError != null) throw listError!;
    if (categoryId != null) return locationsByCategory[categoryId] ?? const [];
    return locations;
  }

  TableDto? table;
  Exception? tableError;
  final List<String> codesAsked = [];

  @override
  Future<TableDto> fetchTable(String code) async {
    codesAsked.add(code);
    if (tableError case final error?) throw error;
    return table!;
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
