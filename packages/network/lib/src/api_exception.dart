import 'api_error_kind.dart';

class ApiException implements Exception {
  const ApiException({required this.kind, this.detail, this.code, this.fieldErrors = const []});

  final ApiErrorKind kind;
  final String? detail;
  final String? code;
  final List<String> fieldErrors;

  static const _temporary = {
    ApiErrorKind.network,
    ApiErrorKind.rateLimited,
    ApiErrorKind.forbidden,
    ApiErrorKind.unknown,
  };

  bool get isTemporary => _temporary.contains(kind);

  @override
  String toString() => 'ApiException(kind: $kind, detail: $detail, code: $code)';
}
