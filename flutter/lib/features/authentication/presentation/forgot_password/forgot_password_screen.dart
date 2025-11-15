import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/features/authentication/domain/exceptions/forgot_password_exception.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_cubit.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_event.dart';
import 'package:taletime/features/authentication/presentation/forgot_password/forgot_password_state.dart';
import 'package:toastification/toastification.dart';
import 'package:taletime/core/utils/input_validator.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ForgotPasswordCubit>(
    create: (_) => context.read<BlocFactory>().get<ForgotPasswordCubit>(),
    child: const _ForgotPasswordView(),
  );
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {

  final emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<ForgotPasswordCubit, ForgotPasswordEvent>(
      listener: _handleEvents,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.textBlack),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height - 100,
            color: Colors.white,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                    builder: (context, state) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Icon(Icons.lock_outline, size: 64, color: AppColors.brandPrimary),
                          const SizedBox(height: 16),
                          Text(
                            'Forgot Password',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter your email address and we will send you a link to reset your password.',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textBlack,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('forgot_password_email_field'),
                            controller: emailController,
                            autofillHints: const [AutofillHints.email],
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'hello@email.com',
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
                            validator: InputValidator.validEmail,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Back to',
                                style: TextStyle(fontSize: 14, color: AppColors.text),
                              ),
                              TextButton(
                                onPressed: state.isLoading ? null : () => Navigator.of(context).pop(),
                                child: Text(
                                  'Login',
                                  style: TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            color: Colors.white,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandPrimary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: state.isLoading
                                  ? null
                                  : () {
                                      if (_formKey.currentState?.validate() == true) {
                                        context.read<ForgotPasswordCubit>().resetPassword(emailController.text.trim());
                                      }
                                    },
                              child: state.isLoading
                                  ? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : Text('Reset Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleEvents(BuildContext context, ForgotPasswordEvent event) {
    final String description;
    final String title;
    final bool isError = event is ForgotPasswordErrorEvent;
    if (event is ForgotPasswordErrorEvent) {
      description = event.exception.getErrorDescription();
      title = event.exception.getErrorTitle();
    } else {
      description = 'Please check your email for password reset instructions.';
      title = 'Check Your Email';
    }

    toastification.show(
      context: context,
      description: Text(description, style: TextStyle()),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      autoCloseDuration: const Duration(seconds: 5),
      type: isError ? ToastificationType.error : ToastificationType.success,
      style: ToastificationStyle.minimal,
      icon: Icon(isError ? Icons.error : Icons.check_circle, color: isError ? Colors.red : Colors.green, size: 24),
      backgroundColor: isError ? Colors.red[50] : Colors.green[50],
    );

    if (event is ForgotPasswordCheckMailEvent) {
      context.pop();
    }
  }
}
