import 'package:amansi_external_links/amansi_external_links.dart';

import '../../../core/platform/external_actions.dart';
import '../../home/data/storefront_location_dto.dart';

String restaurantShareText(StorefrontLocationDto location) {
  final place = placeUri(MapDestination(latitude: location.latitude, longitude: location.longitude));
  return [location.businessDisplayName, location.address, location.phoneNumber, place.toString()].join('\n');
}
