import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/home/data/category_icon.dart';

void main() {
  test('maps a known category name to its icon, case-insensitively', () {
    expect(categoryIconFor('Desserts'), Icons.icecream_outlined);
    expect(categoryIconFor('desserts'), Icons.icecream_outlined);
  });

  test('falls back to a default icon for an unmapped name', () {
    expect(categoryIconFor('Something New'), Icons.restaurant_outlined);
  });
}
