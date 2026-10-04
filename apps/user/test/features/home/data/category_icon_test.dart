import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/category_icon.dart';

void main() {
  test('maps a known category name to its icon, case-insensitively', () {
    expect(categoryIconFor('Desserts'), AmansiIcons.dessert);
    expect(categoryIconFor('desserts'), AmansiIcons.dessert);
  });

  test('falls back to a default icon for an unmapped name', () {
    expect(categoryIconFor('Something New'), AmansiIcons.restaurant);
  });
}
