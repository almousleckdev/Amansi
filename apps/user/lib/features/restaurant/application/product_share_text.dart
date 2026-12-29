import '../../home/data/storefront_location_dto.dart';
import '../data/menu_product_dto.dart';
import 'restaurant_share_text.dart';

String productShareText(MenuProductDto product, StorefrontLocationDto location, String localeName) =>
    '${product.name} · ${product.price.format(localeName)}\n${restaurantShareText(location)}';
