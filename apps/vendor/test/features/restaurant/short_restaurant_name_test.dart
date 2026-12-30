import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/presentation/short_restaurant_name.dart';

void main() {
  for (final (name, shown) in [
    ('Pizza Express Bamako', 'Pizza…'),
    ('Le Relais du Fleuve', 'Le Relais…'),
    ('Chez Awa', 'Chez Awa'),
    ('  Chez Awa  ', 'Chez Awa'),
    ('Supercalifragilistic', 'Supercalifragilistic'),
    ('', ''),
  ]) {
    test('"$name" is shown as "$shown"', () => expect(shortRestaurantName(name), shown));
  }
}
