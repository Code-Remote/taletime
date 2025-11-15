import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_endpoints.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/user/data/models/user_model.dart';
import 'package:taletime/features/user/domain/exceptions/password_exception.dart';

/// Remote data source for user operations
///
/// Handles API calls related to user data
abstract class UserRemoteDataSource {
  /// Fetches the current user's data from the API
  Future<Result<UserModel, AppException>> getCurrentUser();

  /// Updates the user's profile information
  Future<Result<UserModel, AppException>> updateUser({
    String? name,
    String? email,
  });

  /// Updates the user's password
  Future<Result<void, AppException>> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Removes the user's account
  Future<Result<void, AppException>> removeAccount();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  UserRemoteDataSourceImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<UserModel, AppException>> getCurrentUser() async {
    final result = await _apiClient.get(
      ApiEndpoints.user,
      fromJson: UserModel.fromJson,
    );

    return result;
  }

  @override
  Future<Result<UserModel, AppException>> updateUser({
    String? name,
    String? email,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;

    // The /visitor endpoint returns a List with a success message instead of user data
    // So we don't use fromJson here
    final updateResult = await _apiClient.put<void>(
      ApiEndpoints.visitor,
      data: body,
    );

    // If update failed, return the error
    if (updateResult.isFailure) {
      return Result.failure(updateResult.exception);
    }

    // After successful update, fetch the updated user data
    return getCurrentUser();
  }

  @override
  Future<Result<void, AppException>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _apiClient.put(
      ApiEndpoints.newPassword,
      data: {
        'password': currentPassword,
        'new_password': newPassword,
      },
    );
    if (result.isFailure) {
      final exception = result.exception;
      if (exception is ServerMessageException) {
        if (exception.serverMessage.contains('Password dient minimaal 8 karakters te bevatten') ||
            exception.serverMessage.contains('The password field must be at least 8 characters')) {
          return Result.failure(PasswordExceptionNotLongEnough());
        }
        if (exception.serverMessage.contains('passwords do not match')) {
          return Result.failure(PasswordExceptionNoMatch());
        }
        if (exception.serverMessage.contains('Het huidige wachtwoord is niet correct') ||
            exception.serverMessage.contains('The current password is incorrect')) {
          return Result.failure(PasswordExceptionCurrentPasswordIncorrect());
        }
        if (exception.serverMessage.contains('Password en new password dienen verschillend te zijn.')) {
          return Result.failure(PasswordExceptionPasswordNotDifferent());
        }
      }
    }

    return result;
  }

  @override
  Future<Result<void, AppException>> removeAccount() async {
    final result = await _apiClient.delete(
      ApiEndpoints.user,
    );

    return result;
  }
}
