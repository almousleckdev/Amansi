import 'package:flutter/material.dart';

import 'screens/restaurant_screen.dart';

Future<void> openRestaurant(BuildContext context, String locationId, {String? dishId}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RestaurantScreen(locationId: locationId, dishId: dishId),
      ),
    );
