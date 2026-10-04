import 'package:amansi_design_system/amansi_design_system.dart';

const _categoryIcons = <String, AmansiIconData>{
  'african cuisine': AmansiIcons.dinner,
  'grilled food': AmansiIcons.grill,
  'sandwiches': AmansiIcons.sandwich,
  'desserts': AmansiIcons.dessert,
  'drinks': AmansiIcons.drink,
  'breakfast': AmansiIcons.breakfast,
  'fast food': AmansiIcons.fastFood,
};

AmansiIconData categoryIconFor(String name) {
  return _categoryIcons[name.trim().toLowerCase()] ?? AmansiIcons.restaurant;
}
