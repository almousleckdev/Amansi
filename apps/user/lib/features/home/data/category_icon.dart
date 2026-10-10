import 'package:flutter/material.dart';

const _categoryIcons = <String, IconData>{
  'african cuisine': Icons.dinner_dining_outlined,
  'grilled food': Icons.outdoor_grill_outlined,
  'sandwiches': Icons.lunch_dining_outlined,
  'desserts': Icons.icecream_outlined,
  'drinks': Icons.local_drink_outlined,
  'breakfast': Icons.free_breakfast_outlined,
  'fast food': Icons.fastfood_outlined,
};

IconData categoryIconFor(String name) {
  return _categoryIcons[name.trim().toLowerCase()] ?? Icons.restaurant_outlined;
}
