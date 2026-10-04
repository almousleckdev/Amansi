import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/restaurant_share_text.dart';

import '../support/fakes.dart';

void main() {
  test('shares the name, address, phone number and a map link on separate lines', () {
    final text = restaurantShareText(buildLocation());

    expect(text.split('\n'), [
      'Chez Fatou',
      'ACI 2000, Bamako',
      '+22370000000',
      'https://www.google.com/maps/search/?api=1&query=12.6392%2C-8.0029',
    ]);
  });
}
