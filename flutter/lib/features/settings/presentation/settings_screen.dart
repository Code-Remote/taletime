import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/exceptions/network_exception.dart';
import 'package:taletime/core/exceptions/authentication_exception.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/core/theme/app_colors.dart' as theme_colors;
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/theme/text_size_settings.dart';
import 'package:taletime/routing/app_routes.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/features/settings/presentation/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SettingsCubit>(
    create: (_) => context.read<BlocFactory>().get<SettingsCubit>(),
    child: const _SettingsScreen(),
  );
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocPresentationListener<SettingsCubit, SettingsEvent>(
      listener: _handleSettingsEvent,
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.colorScheme.background,
            body: _SettingsView(state: state),
          );
        },
      ),
    );
  }

  void _handleSettingsEvent(BuildContext context, SettingsEvent event) {
    switch (event) {
      case SettingsEventLocalDataCleared(:final success, :final error):
        final message = success
            ? 'Local data cleared successfully! Please restart the app.'
            : 'Failed to clear local data: $error';
        showAppToast(context, description: message, isError: !success, autoCloseDuration: const Duration(seconds: 3));
      case SettingsEventCountryLoadError(:final exception):
        showAppToast(
          context,
          description: _mapExceptionToUserMessage(exception, 'Failed to load country'),
          isError: true,
          autoCloseDuration: const Duration(seconds: 3),
        );
      case SettingsEventUserLoadError(:final exception):
        showAppToast(
          context,
          description: _mapExceptionToUserMessage(exception, 'Failed to load user data'),
          isError: true,
          autoCloseDuration: const Duration(seconds: 3),
        );
      case SettingsEventNavigateToOnboarding():
        // Navigate to onboarding screen after logout
        context.goNamed(AppRoutes.onboarding);
      case SettingsEventRequestParentalVerification(:final targetAgeGroup):
        _showParentalVerificationDialog(context, targetAgeGroup);
      case SettingsEventAgeGroupChanged(:final newAgeGroup):
        showAppToast(
          context,
          description: 'Age group changed to ${newAgeGroup.label}',
          isError: false,
          autoCloseDuration: const Duration(seconds: 3),
        );
      case SettingsEventAgeChangeError(:final exception):
        showAppToast(
          context,
          description: _mapExceptionToUserMessage(exception, 'Failed to change age group'),
          isError: true,
          autoCloseDuration: const Duration(seconds: 3),
        );
      case SettingsEventTextSizeChanged(:final newTextSize):
        showAppToast(
          context,
          description: 'Text size changed to ${newTextSize.label}',
          isError: false,
          autoCloseDuration: const Duration(seconds: 2),
        );
      case SettingsEventTextSizeChangeError(:final exception):
        showAppToast(
          context,
          description: _mapExceptionToUserMessage(exception, 'Failed to change text size'),
          isError: true,
          autoCloseDuration: const Duration(seconds: 3),
        );
    }
  }

  String _mapExceptionToUserMessage(AppException exception, String defaultMessage) {
    // Map specific exception types to user-friendly messages
    // In a real app with localization, this would use translation keys
    return switch (exception) {
      NetworkException() => 'Network error. Please check your connection and try again.',
      AuthenticationException() => 'Authentication error. Please log in again.',
      _ => '$defaultMessage. Please try again.',
    };
  }

  void _showParentalVerificationDialog(BuildContext context, theme_colors.AgeGroup targetAgeGroup) {
    // Generate a simple math problem
    final random = DateTime.now().millisecondsSinceEpoch % 10;
    final a = 5 + random;
    final b = 3 + (random % 5);
    final answer = a + b;

    final controller = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Parent Verification Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'To change the age group, please solve this simple math problem:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Text(
              'What is $a + $b?',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter your answer',
                border: OutlineInputBorder(),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final userAnswer = int.tryParse(controller.text.trim());
              if (userAnswer == answer) {
                Navigator.of(dialogContext).pop();
                context.read<SettingsCubit>().handleConfirmAgeChange(targetAgeGroup);
              } else {
                showAppToast(
                  context,
                  description: 'Incorrect answer. Please try again.',
                  isError: true,
                );
              }
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.state});

  final SettingsState state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderBanner(
                userName: state.userName,
                showUserName: !state.isGuest,
                isUnknown: state.isUnknown,
                appVersion: state.appVersion,
              ),
              const SizedBox(height: 8),
              _SettingsMenuItems(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({required this.userName, required this.showUserName, required this.isUnknown, this.appVersion});

  final String? userName;
  final bool showUserName;
  final bool isUnknown;
  final String? appVersion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overlayColor = theme.colorScheme.surface.withOpacity(0.7);
    final textColor = theme.colorScheme.onSurface;

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/app_logo.png'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.primaryContainer,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: overlayColor,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Greeting text",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                      height: 1.33,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isUnknown)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(textColor),
                        ),
                      ),
                    )
                  else if (showUserName && userName != null)
                    Text(
                      userName!,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                        height: 1.33,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            // App version in bottom-right corner (subtle/obscure)
            if (appVersion != null)
              Positioned(
                bottom: 8,
                right: 12,
                child: Text(
                  appVersion!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: textColor.withOpacity(0.5),
                    height: 1.2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsMenuItems extends StatelessWidget {
  const _SettingsMenuItems({required this.state});

  final SettingsState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Show retry option if user state is unknown
        if (state.isUnknown)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.borderPrimary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderPrimary),
            ),
            child: Column(
              children: [
                const Icon(Icons.info_outline, color: AppColors.text, size: 32),
                const SizedBox(height: 8),
                const Text(
                  'Unable to load user data',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textBlack),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Check your internet connection and try again',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.text),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => context.read<SettingsCubit>().retryLoadUser(),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
          ),

        // Age Group Selection (always visible for TaleTime)
        _MenuItem(
          icon: Icons.child_care,
          title: "Age Group",
          trailing: _AgeGroupTrailing(
            ageGroup: state.ageGroup,
            onTap: () => _showAgeGroupSelection(context, state.ageGroup),
          ),
          onTap: () => _showAgeGroupSelection(context, state.ageGroup),
        ),

        // Text Size Selection (always visible for TaleTime)
        _MenuItem(
          icon: Icons.text_fields,
          title: "Text Size",
          trailing: _TextSizeTrailing(
            textSize: state.textSize,
            onTap: () => _showTextSizeSelection(context, state.textSize),
          ),
          onTap: () => _showTextSizeSelection(context, state.textSize),
        ),

        // About & Help (always visible)
        _MenuItem(
          icon: Icons.help_outline,
          title: "About & Help",
          onTap: () => context.pushNamed(AppRoutes.about),
        ),

        // Account Settings (only for logged-in users, hide if unknown)
        if (!state.isGuest && !state.isUnknown)
          _MenuItem(
            icon: Icons.person,
            title: "Placeholder text",
            onTap: () => context.pushNamed(AppRoutes.account),
          ),

        // Country Selection (always visible)
        _MenuItem(
          icon: Icons.language,
          title: "Placeholder text",
          trailing: _CountryTrailing(countryLabel: state.selectedCountryLabel),
          onTap: () async {
            await context.pushNamed(AppRoutes.selectCountry);
            // Reload country when returning from country selection
            if (context.mounted) {
              await context.read<SettingsCubit>().reloadCountry(showError: true);
            }
          },
        ),

        // Logout (only for logged-in users, hide if unknown)
        if (!state.isGuest && !state.isUnknown)
          _MenuItem(
            icon: Icons.logout,
            title: "Placeholder text",
            onTap: () {
              _showLogoutConfirmation(context);
            },
          ),

        // Guest Login (only for guests, hide if unknown)
        if (state.isGuest && !state.isUnknown)
          _MenuItem(
            icon: Icons.login,
            title: "Placeholder text",
            onTap: () => context.pushNamed(AppRoutes.registration),
          ),

        // Developer: Clear Local Data (only in debug mode)
        // if (kDebugMode)
        _MenuItem(
          icon: Icons.delete_forever,
          title: '[DEV] Clear All Local Data',
          onTap: () {
            _showClearDataConfirmation(context);
          },
        ),
        _MenuItem(
          icon: Icons.vpn_key,
          title: 'FCM token',
          onTap: () => context.goNamed(AppRoutes.developerOptions),
        ),
      ],
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('logout'),
        actions: [
          TextButton(onPressed: () => dialogContext.read<SettingsCubit>().logout(), child: Text('logout')),
          TextButton(onPressed: () => dialogContext.pop(), child: Text('cancel')),
        ],
      ),
    );
  }

  void _showClearDataConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear All Local Data?'),
        content: const Text(
          'This will clear all stored data including:\n'
          '• Secure storage\n'
          '• Shared preferences\n'
          '• All cached data\n\n'
          'You will need to restart the app after this action.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<SettingsCubit>().clearAllLocalData();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showAgeGroupSelection(BuildContext context, theme_colors.AgeGroup? currentAgeGroup) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Select Age Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: theme_colors.AgeGroup.values.map((ageGroup) {
            return RadioListTile<theme_colors.AgeGroup>(
              title: Text(ageGroup.label),
              subtitle: Text(_getAgeGroupDescription(ageGroup)),
              value: ageGroup,
              groupValue: currentAgeGroup,
              onChanged: (value) {
                Navigator.of(dialogContext).pop();
                if (value != null && value != currentAgeGroup) {
                  context.read<SettingsCubit>().handleRequestAgeChange(value);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  String _getAgeGroupDescription(theme_colors.AgeGroup ageGroup) {
    return switch (ageGroup) {
      theme_colors.AgeGroup.young => 'Simple stories with big pictures',
      theme_colors.AgeGroup.middle => 'Fun adventures and magical tales',
      theme_colors.AgeGroup.older => 'Epic quests and mysteries',
    };
  }

  void _showTextSizeSelection(BuildContext context, TextSizeScale? currentTextSize) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Select Text Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: TextSizeScale.values.map((textSize) {
            return RadioListTile<TextSizeScale>(
              title: Text(
                textSize.label,
                style: TextStyle(fontSize: 14 * textSize.scaleFactor),
              ),
              subtitle: Text(
                'Scale: ${(textSize.scaleFactor * 100).toInt()}%',
                style: TextStyle(fontSize: 12 * textSize.scaleFactor),
              ),
              value: textSize,
              groupValue: currentTextSize ?? TextSizeScale.medium,
              onChanged: (value) {
                Navigator.of(dialogContext).pop();
                if (value != null && value != currentTextSize) {
                  context.read<SettingsCubit>().handleTextSizeChange(value);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.title, required this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 8),

        Icon(
          icon,
          color: AppColors.text,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.borderPrimary, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: AppColors.textBlack, fontSize: 14, fontWeight: FontWeight.w400),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CountryTrailing extends StatelessWidget {
  const _CountryTrailing({required this.countryLabel});

  final String? countryLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          countryLabel ?? '',
          style: const TextStyle(color: AppColors.textBlack, fontSize: 16, fontWeight: FontWeight.w500, height: 1.5),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right,
          color: AppColors.textBlack,
          size: 24,
        ),
      ],
    );
  }
}

class _AgeGroupTrailing extends StatelessWidget {
  const _AgeGroupTrailing({required this.ageGroup, required this.onTap});

  final theme_colors.AgeGroup? ageGroup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        if (ageGroup != null)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: ageGroup!.colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ageGroup!.colors.primary.withOpacity(0.3),
              ),
            ),
            child: Text(
              ageGroup!.label,
              style: TextStyle(
                color: ageGroup!.colors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        else
          const Text(
            'Not set',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right,
          color: AppColors.textBlack,
          size: 24,
        ),
      ],
    );
  }
}

class _TextSizeTrailing extends StatelessWidget {
  const _TextSizeTrailing({required this.textSize, required this.onTap});

  final TextSizeScale? textSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentTextSize = textSize ?? TextSizeScale.medium;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Text(
            currentTextSize.label,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chevron_right,
          color: AppColors.textBlack,
          size: 24,
        ),
      ],
    );
  }
}
