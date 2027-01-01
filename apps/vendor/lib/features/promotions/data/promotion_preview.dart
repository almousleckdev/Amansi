import 'dish_example.dart';

class PromotionPreview {
  const PromotionPreview({this.example, this.recentlyRaisedDishes = const []});

  factory PromotionPreview.fromJson(Map<String, dynamic> json) => PromotionPreview(
    example: json['example'] == null ? null : DishExample.fromJson(json['example'] as Map<String, dynamic>),
    recentlyRaisedDishes: (json['recentlyRaisedDishes'] as List<dynamic>).cast<String>(),
  );

  final DishExample? example;
  final List<String> recentlyRaisedDishes;

  bool get canBePublished => recentlyRaisedDishes.isEmpty;
}
