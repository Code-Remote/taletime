import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';

/// Abstract interface for API client operations.
/// 
/// This interface defines the contract for making HTTP requests to the API.
/// It uses the Result pattern for explicit error handling, ensuring that
/// all failure modes are visible in the type signature.
/// 
/// Implementations should handle:
/// - Authentication via token providers
/// - Localization via country code providers
/// - Error mapping to domain exceptions
/// - Response caching strategies
abstract class ApiClient {
  /// Performs a GET request to the specified path.
  /// 
  /// [path] The API endpoint path (relative to base URL)
  /// [queryParameters] Optional query parameters for the request
  /// [fromJson] Optional function to deserialize the response
  /// 
  /// Returns a [Result] containing the response data or an exception.
  Future<Result<T, AppException>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  });

  /// Performs a POST request to the specified path.
  /// 
  /// [path] The API endpoint path (relative to base URL)
  /// [data] The request body data
  /// [queryParameters] Optional query parameters for the request
  /// [fromJson] Optional function to deserialize the response
  /// 
  /// Returns a [Result] containing the response data or an exception.
  Future<Result<T, AppException>> post<T>(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  });

  /// Performs a PUT request to the specified path.
  /// 
  /// [path] The API endpoint path (relative to base URL)
  /// [data] The request body data
  /// [queryParameters] Optional query parameters for the request
  /// [fromJson] Optional function to deserialize the response
  /// 
  /// Returns a [Result] containing the response data or an exception.
  Future<Result<T, AppException>> put<T>(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  });

  /// Performs a DELETE request to the specified path.
  /// 
  /// [path] The API endpoint path (relative to base URL)
  /// [queryParameters] Optional query parameters for the request
  /// [fromJson] Optional function to deserialize the response
  /// 
  /// Returns a [Result] containing the response data or an exception.
  Future<Result<T, AppException>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  });
}