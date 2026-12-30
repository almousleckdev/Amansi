enum SubscriptionStatus {
  current('CURRENT'),
  grace('GRACE'),
  lapsed('LAPSED');

  const SubscriptionStatus(this.apiName);

  factory SubscriptionStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown subscription status', name),
  );

  final String apiName;
}
