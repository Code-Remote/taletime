import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/authentication/domain/entities/authentication_status.dart';
import 'package:rxdart/rxdart.dart';

/// Repository interface for authentication-related operations.
///
/// This abstract class defines the contract for authentication operations
/// following clean architecture principles. It isolates the domain layer
/// from external dependencies and provides a clear API for authentication
/// functionality.
///
/// The repository uses the Result pattern for explicit error handling,
/// ensuring that all failure modes are visible in the type signature.
abstract class AuthenticationRepository {
  Future<Result<void, AppException>> login({required String email, required String password});

  Future<Result<void, AppException>> register({required String email, required String name});

  Future<Result<void, AppException>> forgotPassword({required String email});

  Future<Result<void, AppException>> logout();

  ValueStream<AuthenticationStatus> get observeAuthenticationStatus;
  bool get isAuthenticated;

  /// Sets up a new password for a user account
  ///
  /// This is used during registration or password reset flows.
  /// On success, automatically logs in the user and stores the auth token.
  Future<Result<void, AppException>> setupPassword({
    required String email,
    required String password,
    required String confirmPassword,
    required String token,
  });
}
