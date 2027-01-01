import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/restaurant_menu_dto.dart';
import 'menu_section.dart';

List<MenuSection> menuSections(RestaurantMenuDto menu, AppLocalizations l10n) => [
  for (final shelf in arrangeMenu(
    sections: [for (final group in menu.menuGroups) MenuShelf(id: group.id, name: group.name, dishes: group.products)],
    dishesWithoutSection: menu.uncategorized,
    categoryOf: (product) => product.category,
  ))
    MenuSection(id: shelf.id, title: shelf.name ?? l10n.uncategorizedGroupTitle, products: shelf.dishes),
];
