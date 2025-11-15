/// Events that can be emitted by AuthenticationWrapperCubit for UI reactions
sealed class AuthenticationWrapperEvent {
  const AuthenticationWrapperEvent();
}

class LogoutSuccess extends AuthenticationWrapperEvent {
  const LogoutSuccess();
}

class LogoutError extends AuthenticationWrapperEvent {
  const LogoutError({required this.error});

  final String error;
}

class AuthenticationStatusChanged extends AuthenticationWrapperEvent {
  const AuthenticationStatusChanged({required this.isAuthenticated});

  final bool isAuthenticated;
}