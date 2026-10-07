import 'package:dio/dio.dart';
import 'api_error_kind.dart';
import 'api_exception.dart';
import 'session_expired_marker.dart';

class ApiClient {
  ApiClient({required String baseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
        ),
      );

  final Dio dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? bearerToken,
  }) async {
    try {
      return await dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: bearerToken != null
            ? Options(headers: {'Authorization': 'Bearer $bearerToken'})
            : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    String? bearerToken,
  }) async {
    try {
      return await dio.post<dynamic>(
        path,
        data: data,
        options: bearerToken != null
            ? Options(headers: {'Authorization': 'Bearer $bearerToken'})
            : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> put(
    String path, {
    Object? data,
    String? bearerToken,
  }) async {
    try {
      return await dio.put<dynamic>(
        path,
        data: data,
        options: bearerToken != null
            ? Options(headers: {'Authorization': 'Bearer $bearerToken'})
            : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> patch(
    String path, {
    Object? data,
    String? bearerToken,
  }) async {
    try {
      return await dio.patch<dynamic>(
        path,
        data: data,
        options: bearerToken != null
            ? Options(headers: {'Authorization': 'Bearer $bearerToken'})
            : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<dynamic>> delete(String path, {String? bearerToken}) async {
    try {
      return await dio.delete<dynamic>(
        path,
        options: bearerToken != null
            ? Options(headers: {'Authorization': 'Bearer $bearerToken'})
            : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
    if (error.error == sessionExpiredMarker) {
      return const ApiException(kind: ApiErrorKind.sessionExpired);
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiException(kind: ApiErrorKind.network);
    }

    final status = error.response?.statusCode;
    final body = error.response?.data;
    final detail = body is Map ? body['detail'] as String? : null;
    final code = body is Map ? body['code'] as String? : null;
    final errors = body is Map && body['errors'] is List
        ? (body['errors'] as List).map((e) => e.toString()).toList()
        : const <String>[];

    switch (status) {
      case 400:
        return ApiException(
          kind: ApiErrorKind.validation,
          detail: detail,
          code: code,
          fieldErrors: errors,
        );
      case 401:
        return ApiException(
          kind: ApiErrorKind.invalidCredentials,
          detail: detail,
          code: code,
        );
      case 404:
        return ApiException(
          kind: ApiErrorKind.accountNotFound,
          detail: detail,
          code: code,
        );
      case 403:
        if (detail == 'PASSWORD_NOT_SET') {
          return ApiException(
            kind: ApiErrorKind.passwordNotSet,
            detail: detail,
            code: code,
          );
        }
        if (code == 'ACCOUNT_BLOCKED') {
          return ApiException(
            kind: ApiErrorKind.accountBlocked,
            detail: detail,
            code: code,
          );
        }
        if (code == 'ACCOUNT_DELETED') {
          return ApiException(
            kind: ApiErrorKind.accountDeleted,
            detail: detail,
            code: code,
          );
        }
        return ApiException(
          kind: ApiErrorKind.unknown,
          detail: detail,
          code: code,
        );
      case 409:
        return ApiException(
          kind: ApiErrorKind.domainRuleViolated,
          detail: detail,
          code: code,
        );
      case 410:
        return ApiException(
          kind: ApiErrorKind.expired,
          detail: detail,
          code: code,
        );
      case 422:
        return ApiException(
          kind: ApiErrorKind.domainRuleViolated,
          detail: detail,
          code: code,
        );
      case 429:
        return ApiException(
          kind: ApiErrorKind.rateLimited,
          detail: detail,
          code: code,
        );
      default:
        return ApiException(
          kind: ApiErrorKind.unknown,
          detail: detail,
          code: code,
        );
    }
  }
}
