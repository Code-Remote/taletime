/// Parameters for SetPasswordScreen
class SetPasswordParams {
  const SetPasswordParams({
    required this.email,
    required this.firstName,
    required this.token,
    required this.isResetPassword,
  });

  final String email;
  final String firstName;
  final String token;

  final bool isResetPassword;
}
