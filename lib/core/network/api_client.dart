import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/preferences_service.dart';

enum ApiErrorKind { network, rateLimited, notFound, server, unknown }

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.kind = ApiErrorKind.unknown,
    this.statusCode,
  });
  final String message;
  final ApiErrorKind kind;
  final int? statusCode;

  bool get isRateLimited => kind == ApiErrorKind.rateLimited;
  bool get isOffline => kind == ApiErrorKind.network;

  factory ApiException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    if (code == 429) {
      return ApiException(
        'Too many requests',
        kind: ApiErrorKind.rateLimited,
        statusCode: code,
      );
    }
    if (code == 404) {
      return ApiException(
        'Not found',
        kind: ApiErrorKind.notFound,
        statusCode: code,
      );
    }
    if (code != null && code >= 500) {
      return ApiException(
        'Server error ($code)',
        kind: ApiErrorKind.server,
        statusCode: code,
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return ApiException(
        'Network unavailable',
        kind: ApiErrorKind.network,
        statusCode: code,
      );
    }
    return ApiException(e.message ?? 'Request failed', statusCode: code);
  }

  @override
  String toString() => 'ApiException($kind, $statusCode): $message';
}

/// Configured Dio client. Throws [ApiException] (never raw DioException).
class ApiClient {
  ApiClient(String baseUrl) : dio = _create(baseUrl);
  final Dio dio;

  static Dio _create(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: false, responseBody: false),
      );
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, handler) => handler.next(
          DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            type: e.type,
            error: ApiException.fromDio(e),
          ),
        ),
      ),
    );
    return dio;
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return (await dio.get<dynamic>(path, queryParameters: query)).data;
    } on DioException catch (e) {
      throw (e.error is ApiException
          ? e.error! as ApiException
          : ApiException.fromDio(e));
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      return (await dio.post<dynamic>(path, data: body)).data;
    } on DioException catch (e) {
      throw (e.error is ApiException
          ? e.error! as ApiException
          : ApiException.fromDio(e));
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      return (await dio.delete<dynamic>(path)).data;
    } on DioException catch (e) {
      throw (e.error is ApiException
          ? e.error! as ApiException
          : ApiException.fromDio(e));
    }
  }
}

final apiBaseUrlProvider = Provider<String>((ref) {
  final override = ref.watch(
    appSettingsProvider.select((s) => s.apiBaseUrlOverride),
  );
  return AppConfig.resolve(override: override);
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(apiBaseUrlProvider));
});

/// Convenience: repositories depend on this; presentation never sees Dio.
final dioProvider = Provider<Dio>((ref) => ref.watch(apiClientProvider).dio);
