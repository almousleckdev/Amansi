import 'dish_option.dart';

class DishChoice {
  const DishChoice({
    this.id,
    required this.name,
    required this.required,
    required this.minimum,
    required this.maximum,
    required this.displayOrder,
    required this.options,
  });

  factory DishChoice.fromJson(Map<String, dynamic> json) => DishChoice(
    id: json['id'] as String,
    name: json['name'] as String,
    required: json['required'] as bool,
    minimum: json['minSelections'] as int,
    maximum: json['maxSelections'] as int,
    displayOrder: json['displayOrder'] as int,
    options: [
      for (final option in json['options'] as List<dynamic>) DishOption.fromJson(option as Map<String, dynamic>),
    ],
  );

  final String? id;
  final String name;
  final bool required;
  final int minimum;
  final int maximum;
  final int displayOrder;
  final List<DishOption> options;

  bool get allowsSeveral => maximum > 1;
}
