import 'api_error_kind.dart';

export 'api_error_kind.dart';

class ApiException implements Exception {
  const ApiException({required this.kind, this.detail, this.code, this.fieldErrors = const []});

  final ApiErrorKind kind;
  final String? detail;
  final String? code;
  final List<String> fieldErrors;

  @override
  String toString() => 'ApiException(kind: $kind, code: $code, detail: $detail)';
}
