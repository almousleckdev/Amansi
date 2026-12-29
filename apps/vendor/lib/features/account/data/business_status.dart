enum BusinessStatus {
  pendingReview('PENDING_REVIEW'),
  rejected('REJECTED'),
  active('ACTIVE'),
  suspended('SUSPENDED'),
  deactivated('DEACTIVATED'),
  deleted('DELETED');

  const BusinessStatus(this.apiName);

  factory BusinessStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown business status', name),
  );

  final String apiName;
}
