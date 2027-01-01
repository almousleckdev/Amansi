import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/home/data/day_hours_dto.dart';
import 'package:user_app/features/home/data/preview_product_dto.dart';
import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/promotions/data/dish_price_promotion_dto.dart';
import 'package:user_app/features/restaurant/data/restaurant_menu_dto.dart';
import 'package:user_app/features/restaurant/data/menu_group_dto.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';

MoneyDto xof(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

StorefrontLocationDto buildLocation({
  String id = 'loc-1',
  bool canOrder = true,
  String? cannotOrderReason,
  String availability = 'OPEN',
  String? coverImageUrl,
  RatingSummaryDto? rating,
  double? distanceMeters,
  bool acceptsBookings = true,
  List<DayHoursDto>? openingHours,
  List<PreviewProductDto> previewProducts = const [],
  DateTime? newSince,
}) => StorefrontLocationDto(
  businessId: 'business-1',
  id: id,
  name: 'ACI 2000',
  address: 'ACI 2000, Bamako',
  latitude: 12.6392,
  longitude: -8.0029,
  phoneNumber: '+22370000000',
  openingHours:
      openingHours ??
      [
        for (var day = DateTime.monday; day <= DateTime.sunday; day++)
          DayHoursDto(weekday: day, opensAt: '08:00', closesAt: '22:00'),
      ],
  businessDisplayName: 'Chez Fatou',
  availability: availability,
  businessCoverImageUrl: coverImageUrl,
  rating: rating,
  distanceMeters: distanceMeters,
  acceptsBookings: acceptsBookings,
  canOrder: canOrder,
  cannotOrderReason: cannotOrderReason,
  previewProducts: previewProducts,
  newSince: newSince,
);

OptionGroupDto buildSizeGroup() => OptionGroupDto(
  id: 'size',
  name: 'Size',
  required: true,
  minSelections: 1,
  maxSelections: 1,
  options: [
    OptionDto(id: 'regular', name: 'Regular', priceDelta: xof(0)),
    OptionDto(id: 'large', name: 'Large', priceDelta: xof(500)),
  ],
);

MenuProductDto buildProduct({
  String id = 'p-1',
  String name = 'Cheeseburger',
  int price = 2500,
  List<OptionGroupDto> optionGroups = const [],
  List<String> images = const [],
  MenuCategory? category,
  DishPricePromotionDto? promotion,
  bool isNew = false,
}) => MenuProductDto(
  id: id,
  name: name,
  description: 'Beef and cheese',
  price: xof(price),
  images: images,
  optionGroups: optionGroups,
  category: category,
  promotion: promotion,
  isNew: isNew,
);

RestaurantMenuDto buildMenu({
  StorefrontLocationDto? location,
  List<MenuGroupDto>? menuGroups,
  List<MenuProductDto> uncategorized = const [],
}) => RestaurantMenuDto(
  location: location ?? buildLocation(),
  menuGroups:
      menuGroups ??
      [
        MenuGroupDto(
          id: 'g-1',
          name: 'Burgers',
          products: [
            buildProduct(optionGroups: [buildSizeGroup()]),
          ],
        ),
        MenuGroupDto(
          id: 'g-2',
          name: 'Drinks',
          products: [buildProduct(id: 'p-2', name: 'Water', price: 300)],
        ),
      ],
  uncategorized: uncategorized,
);
