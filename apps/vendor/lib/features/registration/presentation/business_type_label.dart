import '../../../l10n/generated/app_localizations.dart';
import '../data/business_type.dart';

String businessTypeLabel(AppLocalizations l10n, BusinessType type) => switch (type) {
  BusinessType.restaurant => l10n.typeRestaurant,
  BusinessType.fastFood => l10n.typeFastFood,
  BusinessType.coffeeShop => l10n.typeCoffeeShop,
  BusinessType.bakery => l10n.typeBakery,
  BusinessType.dessertShop => l10n.typeDessertShop,
  BusinessType.foodTruck => l10n.typeFoodTruck,
  BusinessType.groceryStore => l10n.typeGroceryStore,
  BusinessType.freshMarket => l10n.typeFreshMarket,
  BusinessType.floristGiftShop => l10n.typeFloristGiftShop,
  BusinessType.other => l10n.typeOther,
};
