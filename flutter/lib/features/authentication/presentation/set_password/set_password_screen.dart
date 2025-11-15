import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/core/utils/input_validator.dart';
import 'package:taletime/features/authentication/domain/exceptions/set_password_exception.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_cubit.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_event.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_params.dart';
import 'package:taletime/features/authentication/presentation/set_password/set_password_state.dart';
import 'package:taletime/routing/app_routes.dart';

class SetPasswordScreen extends StatelessWidget {
  const SetPasswordScreen({
    required this.params,
    super.key,
  });

  final SetPasswordParams params;

  @override
  Widget build(BuildContext context) => BlocProvider<SetPasswordCubit>(
    create: (_) => context.read<BlocFactory>().getWithParam<SetPasswordCubit, SetPasswordParams>(params),
    child: const _SetPasswordView(),
  );
}

class _SetPasswordView extends StatefulWidget {
  const _SetPasswordView();

  @override
  State<_SetPasswordView> createState() => _SetPasswordViewState();
}

class _SetPasswordViewState extends State<_SetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<SetPasswordCubit, SetPasswordEvent>(
      listener: _handleEvents,
      child: BlocBuilder<SetPasswordCubit, SetPasswordState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: state.isResetPassword
                ? IconButton(
                    icon: Icon(Icons.arrow_back, color: AppColors.textBlack),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            ),
            body: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 40),
                      Icon(
                        Icons.lock_reset,
                        size: 64,
                        color: AppColors.brandPrimary,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        state.isResetPassword ? "Reset Password" : "Set Password",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Please enter your new password",
                        style: TextStyle(fontSize: 16, color: AppColors.text),
                      ),
                      if (state.email.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          "Account: ${state.email}",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textBlack,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        "New Password",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: InputValidator.validPassword,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Enter new password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.borderPrimary),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.borderPrimary),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.brandPrimary, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.textError),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Confirm Password",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _confirmPasswordController,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return InputValidator.validPassword(value);
                        },
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Confirm new password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.borderPrimary),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.borderPrimary),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.brandPrimary, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: AppColors.textError),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPrimary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: state.isSubmitting ? null : _handleSubmit,
                          child: state.isSubmitting
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                "Set Password",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<SetPasswordCubit>().submit(
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
    }
  }

  void _handleEvents(BuildContext context, SetPasswordEvent event) {
    if (event is SetPasswordSuccessEvent) {
      showAppToast(
        context,
        title: "Success",
        description: "Your password has been set successfully",
      );
      context.goNamed(AppRoutes.deals);
    } else if (event is SetPasswordEventException) {
      final exception = event.exception;
      String message = "An error occurred while setting your password";

      if (exception is SetPasswordTokenExpiredException) {
        message = "The password reset link has expired. Please request a new one.";
      } else if (exception is SetPasswordTokenInvalidException) {
        message = "The password reset link is invalid. Please request a new one.";
      } else if (exception is SetPasswordExceptionEmailNotFound) {
        message = "Email not found. Please check your email address.";
      }

      showAppToast(
        context,
        isError: true,
        title: "Error",
        description: message,
      );
    }
  }
}