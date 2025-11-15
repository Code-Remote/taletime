part of 'registration_cubit.dart';

/// Represents the current state of the registration process.
///
/// This state manages form data, validation errors, loading state,
/// and error conditions for the registration flow. It follows the
/// single state class pattern with copyWith for immutable updates.
class RegistrationState extends Equatable {
  const RegistrationState({
    this.email = '',
    this.name = '',
    this.isLoading = false,
    this.hasError = false,
    this.exception,
  });

  /// The email address entered by the user
  final String email;

  /// The name entered by the user
  final String name;

  /// Whether a registration operation is in progress
  final bool isLoading;

  /// Whether a general error has occurred
  final bool hasError;

  /// The authentication exception that occurred
  final AppException? exception;

  /// Helper getters for common state checks
  bool get isInitial => email.isEmpty && name.isEmpty && !isLoading && !hasError;

  bool get canSubmit => email.isNotEmpty && name.isNotEmpty && !isLoading;

  /// Creates a copy of this state with updated values
  RegistrationState copyWith({
    String? email,
    String? name,
    bool? isLoading,
    bool? hasError,
    AppException? exception,
    bool clearErrorMessage = false,
  }) {
    return RegistrationState(
      email: email ?? this.email,
      name: name ?? this.name,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      exception: clearErrorMessage ? null : (exception ?? this.exception),
    );
  }

  @override
  List<Object?> get props => [email, name, isLoading, hasError, exception];
}
