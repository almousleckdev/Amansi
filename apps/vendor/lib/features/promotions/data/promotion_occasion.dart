enum PromotionOccasion {
  opening('OPENING'),
  newDish('NEW_DISH'),
  newAddress('NEW_ADDRESS'),
  anniversary('ANNIVERSARY'),
  feast('FEAST'),
  quietHours('QUIET_HOURS'),
  matchNight('MATCH_NIGHT'),
  festival('FESTIVAL'),
  other('OTHER');

  const PromotionOccasion(this.apiName);

  factory PromotionOccasion.fromApi(String name) =>
      values.firstWhere((occasion) => occasion.apiName == name, orElse: () => other);

  final String apiName;
}
