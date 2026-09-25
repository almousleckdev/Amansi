import 'package:dio/dio.dart';
import 'api_exception.dart';

class ApiClient {
  ApiException mapError(DioException error) => _mapError(error);
  ApiClient({required String baseUrl})
      : dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 15)));

  final Dio dio;

  Future<Response<dynamic>> post(String path, {Object? data, String? bearerToken}) async {
    try {
      return await dio.post<dynamic>(
        path,
        data: data,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

 
  Future<Response<dynamic>> put(String path, {Object? data, String? bearerToken}) async {
    try {
      return await dio.put<dynamic>(
        path,
        data: data,
        options: bearerToken != null ? Options(headers: {'Authorization': 'Bearer $bearerToken'}) : null,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  ApiException _mapError(DioException error) {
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
        return ApiException(kind: ApiErrorKind.validation, detail: detail, fieldErrors: errors);
      case 401:
        return ApiException(kind: ApiErrorKind.invalidCredentials, detail: detail);
      case 404:
        return ApiException(kind: ApiErrorKind.accountNotFound, detail: detail);
      case 403:
        if (code == 'ACCOUNT_REMOVED') {
          return ApiException(kind: ApiErrorKind.accountRemoved, detail: detail);
        }
        if (detail == 'PASSWORD_NOT_SET') {
          return ApiException(kind: ApiErrorKind.passwordNotSet, detail: detail);
        }
        return ApiException(kind: ApiErrorKind.unknown, detail: detail);
      case 410:
        return ApiException(kind: ApiErrorKind.expired, detail: detail);
      case 422:
        return ApiException(kind: ApiErrorKind.domainRuleViolated, detail: detail);
      case 429:
        return ApiException(kind: ApiErrorKind.rateLimited, detail: detail);
      default:
        return ApiException(kind: ApiErrorKind.unknown, detail: detail);
    }
  }
}
