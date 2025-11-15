import 'package:equatable/equatable.dart';
import 'package:taletime/core/exceptions/app_exception.dart';

/// Represents the different states of the login process.
///
/// This sealed class ensures that all possible login states are explicitly
/// handled in the UI layer, providing compile-time guarantees about state management.
///
/// The states follow a typical async operation pattern:
/// - Initial: Starting state
/// - Loading: Operation in progress
/// - Success: Operation completed successfully
/// - Error: Operation failed with an error message
class LoginState extends Equatable {
  const LoginState({
    this.isLoading = false,
    this.exception,
  });

  final bool isLoading;
  final AppException? exception;

  @override
  List<Object?> get props => [isLoading, exception];

  LoginState copyWith({
    bool? isLoading,
    AppException? exception,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      exception: exception,
    );
  }
}
