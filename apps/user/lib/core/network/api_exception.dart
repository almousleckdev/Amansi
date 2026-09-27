enum ApiErrorKind {
  validation,
  invalidCredentials,
  rateLimited,
  expired,
  domainRuleViolated,
  passwordNotSet,
  accountNotFound,
  accountBlocked,
  accountDeleted,
  network,
  unknown,
  sessionExpired,
}

class ApiException implements Exception {
  const ApiException({required this.kind, this.detail, this.fieldErrors = const []});

  final ApiErrorKind kind;
  final String? detail;
  final List<String> fieldErrors;

  @override
  String toString() => 'ApiException(kind: $kind, detail: $detail)';
}
