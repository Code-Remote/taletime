import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/exceptions/serialization_exception.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_token_provider.dart';
import 'package:taletime/core/network/api_country_code_provider.dart';
import 'package:taletime/core/utils/result.dart';

/// Dio-based implementation of ApiClient.
/// 
/// This implementation uses separate providers for tokens and country codes,
/// following the Interface Segregation Principle. This design allows for:
/// - Independent testing of auth and localization
/// - Different sources for tokens vs country codes
/// - Flexible composition of providers
class ApiClientDio implements ApiClient {
  ApiClientDio({
    required String baseUrl,
    required ApiTokenProvider tokenProvider,
    required ApiCountryCodeProvider countryCodeProvider,
    Dio? dio,
  }) : _tokenProvider = tokenProvider,
       _countryCodeProvider = countryCodeProvider,
       _dio = dio ?? Dio() {
    _dio.options.baseUrl = baseUrl;
    _initializeInterceptors();
  }

  final Dio _dio;
  final ApiTokenProvider _tokenProvider;
  final ApiCountryCodeProvider _countryCodeProvider;

  final _cacheStore = MemCacheStore();
  late final _cacheOptions = CacheOptions(
    store: _cacheStore,
    policy: CachePolicy.request,
    hitCacheOnErrorCodes: [401, 403],
    maxStale: const Duration(days: 7),
    priority: CachePriority.normal,
    cipher: null,
    keyBuilder: CacheOptions.defaultCacheKeyBuilder,
    allowPostMethod: false,
  );

  void _initializeInterceptors() {
    _dio.interceptors.add(DioCacheInterceptor(options: _cacheOptions));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Get token from the token provider
          final token = await _tokenProvider.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          
          // Get country code from the country code provider
          final countryCode = await _countryCodeProvider.getCountryCode();
          
          options.headers['Content-Type'] = 'application/json';
          options.headers['Accept'] = 'application/json';
          options.queryParameters['country_code'] = countryCode;

          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  @override
  Future<Result<T, AppException>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: queryParameters);

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return Result.failure(_handleError(e));
    }
  }

  @override
  Future<Result<T, AppException>> post<T>(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data, queryParameters: queryParameters);

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return Result.failure(_handleError(e));
    }
  }

  @override
  Future<Result<T, AppException>> put<T>(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data, queryParameters: queryParameters);

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return Result.failure(_handleError(e));
    }
  }

  @override
  Future<Result<T, AppException>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(path, queryParameters: queryParameters);

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      return Result.failure(_handleError(e));
    }
  }

  Result<T, AppException> _handleResponse<T>(
    Response<dynamic> response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    final data = response.data;
    if (data == null) {
      developer.log(
        'Response data is null',
        name: 'ApiClient',
        error: 'Null response data received from ${response.requestOptions.path}',
      );
      return Result.failure(UnknownNetworkException(error: 'Response data is null'));
    }

    if (fromJson != null) {
      // fromJson expects Map<String, dynamic>, so data must be a Map
      if (data is! Map<String, dynamic>) {
        developer.log(
          'Type mismatch in response',
          name: 'ApiClient',
          error: 'Expected Map<String, dynamic> but got ${data.runtimeType} from ${response.requestOptions.path}',
        );
        return Result.failure(ParseException('Expected Map<String, dynamic> for fromJson, but got ${data.runtimeType}'));
      }
      try {
        final result = fromJson(data);
        return Result.success(result);
      } catch (e, stackTrace) {
        developer.log(
          'Failed to parse response',
          name: 'ApiClient',
          error: e,
          stackTrace: stackTrace,
        );
        return Result.failure(ParseException('Failed to parse response: $e'));
      }
    }

    // For direct casting, return the data as-is
    try {
      return Result.success(data as T);
    } catch (e, stackTrace) {
      developer.log(
        'Failed to cast response data',
        name: 'ApiClient',
        error: 'Failed to cast to type $T: $e',
        stackTrace: stackTrace,
      );
      return Result.failure(ParseException('Failed to cast response data to type $T: $e'));
    }
  }

  AppException _handleError(dynamic error) {
    if (error is DioException) {
      developer.log(
        'DioException occurred',
        name: 'ApiClient',
        error: error,
        stackTrace: error.stackTrace,
      );

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ConnectionTimeoutException();
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;

          developer.log(
            'Bad response from server',
            name: 'ApiClient',
            error: 'Status: $statusCode, Path: $path, Data: ${error.response?.data}',
          );

          if (statusCode == 401) {
            return UnauthenticatedException();
          } else if (statusCode == 403) {
            return AccessForbiddenException();
          } else if (statusCode == 404) {
            return UnknownNetworkException(error: 'Resource not found');
          } else if (statusCode != null && statusCode >= 500) {
            return ServerUnreachableException();
          } else {
            // Try to extract server-specific error message
            final responseData = error.response?.data;
            if (responseData is Map<String, dynamic>) {
              final message = responseData['message'] as String?;
              if (message != null && message.isNotEmpty) {
                return ServerMessageException(
                  serverMessage: message,
                  statusCode: statusCode,
                );
              }
            }
            return UnknownNetworkException(error: 'Request failed with status: $statusCode');
          }
        case DioExceptionType.cancel:
          return UnknownNetworkException(error: 'Request was cancelled');
        case DioExceptionType.connectionError:
          return NoInternetConnectionException();
        case DioExceptionType.badCertificate:
          return UnknownNetworkException(error: 'Certificate error');
        case DioExceptionType.unknown:
          return NetworkException.fromError(error.message ?? error);
      }
    }

    developer.log(
      'Unexpected error',
      name: 'ApiClient',
      error: error,
    );
    return AppException(message: 'Unexpected error: $error');
  }
}