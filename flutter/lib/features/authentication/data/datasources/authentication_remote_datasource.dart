import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/network/api_client.dart';
import 'package:taletime/core/network/api_endpoints.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/authentication/data/models/authentication_data_model.dart';
import 'package:taletime/features/authentication/domain/exceptions/forgot_password_exception.dart';
import 'package:taletime/features/authentication/domain/exceptions/login_exception.dart';
import 'package:taletime/features/authentication/domain/exceptions/registration_exceptions.dart';

/// Response model for checking set password token validity
class SetPasswordTokenResponse {
  const SetPasswordTokenResponse({required this.expired, required this.verified});

  final bool expired;
  final bool verified;
}

abstract class AuthenticationRemoteDataSource {
  Future<Result<AuthenticationDataModel, AppException>> login({required String email, required String password});

  Future<Result<void, AppException>> register({required String email, required String name});

  Future<Result<void, AppException>> forgotPassword({required String email});

  Future<Result<SetPasswordTokenResponse, AppException>> checkSetPasswordToken({
    required String email,
    required String firstName,
    required String token,
  });

  Future<Result<AuthenticationDataModel, AppException>> setupPassword({
    required String email,
    required String password,
    required String confirmPassword,
    required String token,
  });
}

class AuthenticationRemoteDataSourceImpl implements AuthenticationRemoteDataSource {
  AuthenticationRemoteDataSourceImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Result<AuthenticationDataModel, AppException>> login({required String email, required String password}) async {
    final result = await _apiClient.post(
      ApiEndpoints.generateToken,
      data: {'email': email, 'password': password},
      fromJson: AuthenticationDataModel.fromJson,
    );

    if (result.isFailure) {
      final exception = result.exception;
      if (exception is ServerMessageException) {
        if (exception.serverMessage.contains('The provided credentials are incorrect.')) {
          return Result.failure(LoginExceptionInvalidCredentials(message: exception.serverMessage));
        }
      }
    }

    return result;
  }

  @override
  Future<Result<void, AppException>>  register({required String email, required String name}) async {
    final result = await _apiClient.post(ApiEndpoints.register, data: {'email': email, 'name': name});
    if (result.isFailure) {
      final exception = result.exception;
      if (exception is ServerMessageException) {
        if (exception.serverMessage == 'A user with this email address already exists.') {
          return Result.failure(RegistrationExceptionEmailAlreadyExists(message: exception.serverMessage));
        }
      }
    }
    return result;
  }

  @override
  Future<Result<void, AppException>> forgotPassword({required String email}) async {
    final result = await _apiClient.post(ApiEndpoints.resetPassword, data: {'email': email});
    if (result.isFailure) {
      final exception = result.exception;
      if (exception is ServerMessageException) {
        if (exception.serverMessage.contains('No user found')) {
          return const Result.success(null);
        } else {
          return result;
        }
      }
    }
    return result;
  }

  @override
  Future<Result<SetPasswordTokenResponse, AppException>> checkSetPasswordToken({
    required String email,
    required String firstName,
    required String token,
  }) async {
    final result = await _apiClient.post(
      ApiEndpoints.checkTokenExpiration,
      data: {'email': email, 'name': firstName, 'token': token},
      fromJson: (json) =>
          SetPasswordTokenResponse(expired: json['expired'] as bool, verified: json['verified'] as bool),
    );
    return result;
  }

  @override
  Future<Result<AuthenticationDataModel, AppException>> setupPassword({
    required String email,
    required String password,
    required String confirmPassword,
    required String token,
  }) async {
    final result = await _apiClient.post(
      ApiEndpoints.setupPassword,
      data: {'email': email, 'password': password, 'password_confirmation': confirmPassword, 'token': token},
      fromJson: AuthenticationDataModel.fromJson,
    );
    return result;
  }
}
