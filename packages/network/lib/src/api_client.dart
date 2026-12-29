import 'package:dio/dio.dart';

import 'api_error_kind.dart';
import 'api_exception.dart';
import 'session_expired_marker.dart';

class ApiClient {
  ApiClient({required String baseUrl})
    : dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 15)));

  final Dio dio;

  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? queryParameters, String? bearerToken}) =>
      _send(() => dio.get<dynamic>(path, queryParameters: queryParameters, options: _optionsFor(bearerToken)));

  Future<Response<dynamic>> post(String path, {Object? data, String? bearerToken}) =>
      _send(() => dio.post<dynamic>(path, data: data, options: _optionsFor(bearerToken)));

  Future<Response<dynamic>> put(String path, {Object? data, String? bearerToken}) =>
      _send(() => dio.put<dynamic>(path, data: data, options: _optionsFor(bearerToken)));

  Future<Response<dynamic>> patch(String path, {Object? data, String? bearerToken}) =>
      _send(() => dio.patch<dynamic>(path, data: data, options: _optionsFor(bearerToken)));

  Future<Response<dynamic>> delete(String path, {String? bearerToken}) =>
      _send(() => dio.delete<dynamic>(path, options: _optionsFor(bearerToken)));

  Options? _optionsFor(String? bearerToken) =>
      bearerToken == null ? null : Options(headers: {'Authorization': 'Bearer $bearerToken'});

  Future<Response<dynamic>> _send(Future<Response<dynamic>> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw mapError(error);
    }
  }

  ApiException mapError(DioException error) {
    if (error.error == sessionExpiredMarker) {
      return const ApiException(kind: ApiErrorKind.sessionExpired);
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiException(kind: ApiErrorKind.network);
    }
    final body = error.response?.data;
    final detail = body is Map ? body['detail'] as String? : null;
    final code = body is Map ? body['code'] as String? : null;
    final errors = body is Map && body['errors'] is List
        ? (body['errors'] as List).map((e) => e.toString()).toList()
        : const <String>[];
    return switch (error.response?.statusCode) {
      400 => ApiException(kind: ApiErrorKind.validation, detail: detail, code: code, fieldErrors: errors),
      401 => ApiException(kind: ApiErrorKind.invalidCredentials, detail: detail, code: code),
      404 => ApiException(kind: ApiErrorKind.accountNotFound, detail: detail, code: code),
      403 => _forbidden(detail, code),
      409 => ApiException(kind: ApiErrorKind.conflict, detail: detail, code: code),
      410 => ApiException(kind: ApiErrorKind.expired, detail: detail, code: code),
      422 => ApiException(kind: ApiErrorKind.domainRuleViolated, detail: detail, code: code),
      429 => ApiException(kind: ApiErrorKind.rateLimited, detail: detail, code: code),
      _ => ApiException(kind: ApiErrorKind.unknown, detail: detail, code: code),
    };
  }

  ApiException _forbidden(String? detail, String? code) {
    final kind = switch (code) {
      _ when detail == 'PASSWORD_NOT_SET' => ApiErrorKind.passwordNotSet,
      'ACCOUNT_BLOCKED' => ApiErrorKind.accountBlocked,
      'ACCOUNT_DELETED' => ApiErrorKind.accountDeleted,
      'ACCOUNT_REMOVED' => ApiErrorKind.accountRemoved,
      _ => ApiErrorKind.forbidden,
    };
    return ApiException(kind: kind, detail: detail, code: code);
  }
}
