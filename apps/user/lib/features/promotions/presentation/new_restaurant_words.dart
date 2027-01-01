import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/new_restaurant_dto.dart';
import '../data/new_restaurant_reason.dart';

String newRestaurantPlace(NewRestaurantDto restaurant, String localeName) => [
  ?restaurant.category,
  if (restaurant.location.distanceMeters case final meters?) distanceLabel(meters.round(), localeName),
].join(', ');

String newRestaurantReason(AppLocalizations l10n, NewRestaurantDto restaurant) =>
    switch ((restaurant.reason, restaurant.category)) {
      (NewRestaurantReason.likedCategory, final category?) => l10n.newRestaurantLikedCategory(category),
      (NewRestaurantReason.veryClose, _) => l10n.newRestaurantVeryClose,
      _ => l10n.newRestaurantDelivers,
    };
