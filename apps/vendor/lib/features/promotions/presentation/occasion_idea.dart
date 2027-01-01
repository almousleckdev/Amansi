import '../data/promotion_occasion.dart';

enum OccasionIdea {
  opening(PromotionOccasion.opening),
  newDish(PromotionOccasion.newDish),
  newAddress(PromotionOccasion.newAddress),
  anniversary(PromotionOccasion.anniversary),
  newYear(PromotionOccasion.feast),
  ramadan(PromotionOccasion.feast),
  tabaski(PromotionOccasion.feast),
  independence(PromotionOccasion.feast),
  otherFeast(PromotionOccasion.feast),
  quietHours(PromotionOccasion.quietHours),
  matchNight(PromotionOccasion.matchNight),
  festival(PromotionOccasion.festival),
  other(PromotionOccasion.other);

  const OccasionIdea(this.occasion);

  static OccasionIdea? of(PromotionOccasion? occasion) => switch (occasion) {
    null => null,
    PromotionOccasion.feast => otherFeast,
    _ => values.firstWhere((idea) => idea.occasion == occasion),
  };

  final PromotionOccasion occasion;
}
