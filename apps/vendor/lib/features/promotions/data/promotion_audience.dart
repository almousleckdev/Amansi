enum PromotionAudience {
  everyone('EVERYONE'),
  newCustomers('NEW_CUSTOMERS');

  const PromotionAudience(this.apiName);

  factory PromotionAudience.fromApi(String name) => values.firstWhere(
    (audience) => audience.apiName == name,
    orElse: () => throw FormatException('unknown promotion audience', name),
  );

  final String apiName;
}
