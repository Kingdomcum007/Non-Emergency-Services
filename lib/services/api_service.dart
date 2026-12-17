import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../core/config/env_config.dart';
import '../core/errors/app_exception.dart';
import 'token_store.dart';

/// Single HTTP entry point to the NestJS API (plan §5.1).
///
/// - one base URL from `.env` / `--dart-define` (`API_BASE_URL`)
/// - JWT attached automatically from [TokenStore]
/// - errors normalized to [AppException] with `statusCode`
class ApiService {
  ApiService._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'accept': 'application/json'},
      ),
    )..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final token = TokenStore.instance.cachedToken;
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
  }

  static final ApiService instance = ApiService._();

  late final Dio _dio;

  Future<Response<dynamic>> get(String path, {Object? query}) =>
      _guard(() => _dio.get(
            path,
            queryParameters: query is Map<String, dynamic> ? query : null,
          ));

  Future<Response<dynamic>> post(String path, {Object? data}) =>
      _guard(() => _dio.post(path, data: data));

  Future<Response<dynamic>> patch(String path, {Object? data}) =>
      _guard(() => _dio.patch(path, data: data));

  Future<Response<dynamic>> delete(String path) =>
      _guard(() => _dio.delete(path));

  Future<Response<dynamic>> _guard(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      debugPrint('[ApiService ERROR] ${e.type} :: ${e.message} :: '
          '${e.response?.statusCode} :: ${e.response?.data}');
      throw _toAppException(e);
    } catch (e, st) {
      debugPrint('[ApiService ERROR] Unexpected :: $e :: $st');
      throw AppException('Unexpected error: $e');
    }
  }

  AppException _toAppException(DioException e) {
    // Network reachability problems get plain-language messages; controllers
    // only surface `toString()` to the UI.
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return AppException(
          'Cannot reach the server. Check your connection.',
          statusCode: null,
        );
      case DioExceptionType.badCertificate:
        return AppException('Server certificate rejected', statusCode: null);
      case DioExceptionType.cancel:
        return AppException('Request cancelled', statusCode: null);
      case DioExceptionType.badResponse:
        break; // fall through to body parsing below
      default:
        break;
    }

    final code = e.response?.statusCode;
    String message = e.message ?? 'Request failed';
    final data = e.response?.data;
    if (data is Map) {
      final m = data['message'];
      if (m is List && m.isNotEmpty) {
        message = m.join('; ');
      } else if (m != null && m.toString().isNotEmpty) {
        message = m.toString();
      }
    }
    return AppException(message, statusCode: code);
  }
}
