import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/features/authentication/domain/exceptions/login_exception.dart';
import 'package:taletime/features/authentication/presentation/login/login_cubit.dart';
import 'package:taletime/features/authentication/presentation/login/login_event.dart';
import 'package:taletime/features/authentication/presentation/login/login_state.dart';
import 'package:taletime/routing/app_routes.dart';
import 'package:taletime/core/utils/input_validator.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider<LoginCubit>(create: (_) => context.read<BlocFactory>().get<LoginCubit>(), child: const _LoginView());
}

class _LoginView extends StatefulWidget {
  const _LoginView({super.key});

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final loginController = TextEditingController(text: kDebugMode ? 'test@volcano.nl' : '');
  final passwordController = TextEditingController(text: kDebugMode ? '6VJJt86EawJUEf' : '');
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<LoginCubit, LoginEvent>(
      listener: _handleEvents,
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, state) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            bottomSheet: Container(
              color: AppColors.textWhite,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: TextStyle(fontSize: 12, height: 1.33, color: AppColors.text),
                          ),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: state.isLoading
                                ? null
                                : () => context.pushReplacementNamed(AppRoutes.registration),
                            child: Text(
                              "Register",
                              style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SafeArea(
                        child: Container(
                          color: Colors.white,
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
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState?.validate() ?? false) {
                                      context.read<LoginCubit>().login(
                                        email: loginController.text.trim(),
                                        password: passwordController.text,
                                      );
                                    }
                                  },
                            child: state.isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Text("Login", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 60),
                      Text(
                        "Welcome back!",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Please login to continue",
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 40),
                      AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Email",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textBlack,
                                ),
                              ),
                              SizedBox(height: 8),
                              TextFormField(
                                key: const Key('login_email_field'),
                                autofillHints: [AutofillHints.email],
                                controller: loginController,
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
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Password",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textBlack,
                                ),
                              ),
                              SizedBox(height: 8),
                              TextFormField(
                                key: const Key('login_password_field'),
                                autofillHints: [AutofillHints.password],
                                controller: passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  hintText: 'Password',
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
                                validator: InputValidator.validPassword,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Spacer(),
                                  TextButton(
                                    onPressed: state.isLoading ? null : () => context.pushNamed(AppRoutes.forgotPassword),
                                    child: Text(
                                      "Forgot Password?",
                                      style: TextStyle(color: AppColors.brandPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

  void _handleEvents(BuildContext context, LoginEvent event) {
    if (event is LoginSuccessEvent) {
      context.goNamed(AppRoutes.deals);
    } else if (event is LoginErrorEvent) {
      showAppToast(
        context,
        isError: true,
        description: event.exception.getErrorMessage(
          customErrorHandler: (exception) {
            if (exception is LoginExceptionInvalidCredentials) {
              return "Email or password is incorrect";
            }
            return null;
          },
        ),
      );
    }
  }
}
