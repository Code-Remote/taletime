import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/authentication/domain/entities/authentication_status.dart';
import 'package:taletime/features/authentication/domain/exceptions/set_password_exception.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:taletime/features/authentication/data/datasources/authentication_local_datasource.dart';
import 'package:rxdart/rxdart.dart';

class AuthenticationRepositoryProdImpl implements AuthenticationRepository {
  const AuthenticationRepositoryProdImpl({
    required AuthenticationRemoteDataSource remoteDataSource,
    required AuthenticationLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final AuthenticationRemoteDataSource _remoteDataSource;
  final AuthenticationLocalDataSource _localDataSource;

  @override
  ValueStream<AuthenticationStatus> get observeAuthenticationStatus => _localDataSource.observeIsTokenValid
      .map((isTokenValid) => isTokenValid ? AuthenticationStatus.authenticated : AuthenticationStatus.unauthenticated)
      .shareValueSeeded(
        _localDataSource.observeIsTokenValid.value == true
            ? AuthenticationStatus.authenticated
            : AuthenticationStatus.unauthenticated,
      );

  @override
  bool get isAuthenticated => observeAuthenticationStatus.value == AuthenticationStatus.authenticated;

  @override
  Future<Result<void, AppException>> forgotPassword({required String email}) async =>
      _remoteDataSource.forgotPassword(email: email);

  @override
  Future<Result<void, AppException>> login({required String email, required String password}) async {
    final result = await _remoteDataSource.login(email: email, password: password);
    if (result.isSuccess) {
      await _localDataSource.saveToken(result.data.token);
      return const Result.success(null);
    } else {
      return Result.failure(result.exception);
    }
  }

  @override
  Future<Result<void, AppException>> logout() async {
    // Clear authentication token
    final result = await _localDataSource.clearToken();

    // Do not Clear any other user-related cached data here
    // Other features should listen to auth state changes and clear their own data

    return result;
  }

  @override
  Future<Result<void, AppException>> register({required String email, required String name}) =>
      _remoteDataSource.register(email: email, name: name);

  @override
  Future<Result<void, AppException>> setupPassword({
    required String email,
    required String password,
    required String confirmPassword,
    required String token,
  }) async {
    final result = await _remoteDataSource.setupPassword(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      token: token,
    );
    if (result.isSuccess) {
      // Save the authentication token returned from setup password
      await _localDataSource.saveToken(result.data.token);
      return const Result.success(null);
    } else {
      final exception = result.exception;
      if(exception is ServerMessageException){
        if(exception.serverMessage.contains('The email field must be a valid email address')){
          return Result.failure(SetPasswordExceptionIncorrectEmail());
        }else if (exception.serverMessage.contains('This password reset token is invalid')) {
          return Result.failure(SetPasswordTokenInvalidException());
        }else if(exception.serverMessage.contains("We can't find a user with that email address")){
          return Result.failure(SetPasswordExceptionEmailNotFound());
        }
      }
      return Result.failure(result.exception);
    }
  }
}
