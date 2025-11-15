import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/routing/app_routes.dart';

class RegistrationConfirmEmailScreen extends StatelessWidget {
  const RegistrationConfirmEmailScreen({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 80,
                      color: AppColors.brandPrimary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Check Your Email',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        color: AppColors.textBlack,
                        fontWeight: FontWeight.w600
                      ),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w400,
                          height: 1.75,
                        ),
                        children: [
                          TextSpan(text: 'We have sent a confirmation email to '),
                          TextSpan(
                            text: email.isEmpty ? 'your@email.com' : email,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textBlack,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: '. Please check your email and click the link to activate your account.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () {
                        // TODO: Implement resend email functionality
                      },
                      child: Text(
                        'Resend Email',
                        style: TextStyle(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                  onPressed: () => context.pushReplacementNamed(AppRoutes.login),
                  child: Text(
                    'Go to Login',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}