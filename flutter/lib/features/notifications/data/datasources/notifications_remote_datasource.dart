import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_endpoints.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/core/exceptions/app_exception.dart';

/// Remote data source interface for Notifications
///
/// Defines the contract for API operations.
abstract class NotificationsRemoteDataSource {
  /// Send FCM token to the backend
  Future<Result<void, AppException>> sendPushToken(String token);
}

/// API implementation of NotificationsRemoteDataSource
///
/// Wrapper around ApiClient for API communication.
class NotificationsRemoteDataSourceApiImpl implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceApiImpl({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<void, AppException>> sendPushToken(String token) async {
    return _apiClient.post(
      ApiEndpoints.notificationsToken,
      data: {'token': token},
    );
  }
}
