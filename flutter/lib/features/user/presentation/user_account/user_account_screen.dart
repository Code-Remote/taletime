import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/presentation/utils/app_toast.dart';
import 'package:taletime/features/user/presentation/user_account/user_account_cubit.dart';

class UserAccountScreen extends StatelessWidget {
  const UserAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<UserAccountCubit>(
    create: (_) => context.read<BlocFactory>().get<UserAccountCubit>(),
    child: const _UserAccountScreen(),
  );
}

class _UserAccountScreen extends StatefulWidget {
  const _UserAccountScreen();

  @override
  State<_UserAccountScreen> createState() => _UserAccountScreenState();
}

class _UserAccountScreenState extends State<_UserAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<UserAccountCubit, UserAccountEvent>(
      listener: _handleEvent,
      child: BlocBuilder<UserAccountCubit, UserAccountState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTitleTopBar(context),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(children: [const SizedBox(height: 16), _buildSettingsForm(state)]),
                      ),
                    ),
                    _buildSubmitButton(context, state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTitleTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: AppColors.textBlack),
        ),
        const SizedBox(width: 12),
        const Text(
          'Account Settings',
        ),
      ],
    );
  }

  Widget _buildSettingsForm(UserAccountState state) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: 'Name',
            controller: _nameController,
            placeholder: state.user?.name ?? 'accountSettings.name.placeholder',
          ),
          const SizedBox(height: 15),
          _buildTextField(
            label: 'Email',
            controller: _emailController,
            placeholder: state.user?.email ?? 'accountSettings.email.placeholder',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 24),
          _buildPasswordSection(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            boxShadow: const [BoxShadow(color: Color.fromRGBO(2, 6, 23, 0.02), offset: Offset(0, 2), blurRadius: 3)],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            cursorColor: AppColors.backgroundDark,
            decoration: InputDecoration(
              hintText: placeholder,
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              hintStyle: const AppTextStyle(
                color: AppColors.textLight,
                fontSize: 14,
                height: 1.7,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: const BorderSide(color: AppColors.borderPrimary),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: const BorderSide(color: AppColors.borderPrimary),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: const BorderSide(color: AppColors.borderPrimary),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: const BorderSide(color: AppColors.borderPrimary),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.backgroundGrey, borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'accountSettings.password.title',
            style: const AppTextStyle(
              color: AppColors.textBlack,
              fontSize: 14,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 8),
          AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPasswordField(
                  controller: _currentPasswordController,
                  placeholder: 'accountSettings.password.current',
                  obscureText: _obscureCurrentPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureCurrentPassword = !_obscureCurrentPassword;
                    });
                  },
                  autofillHints: const [AutofillHints.password],
                  validator: (value) {
                    // Only validate if any password field has input
                    if (_newPasswordController.text.isNotEmpty || _confirmPasswordController.text.isNotEmpty) {
                      if (value == null || value.isEmpty) {
                        return 'accountSettings.errors.currentPasswordRequired';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                _buildPasswordField(
                  controller: _newPasswordController,
                  placeholder: 'accountSettings.password.new',
                  obscureText: _obscureNewPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 8),
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  placeholder: 'accountSettings.password.confirm',
                  obscureText: _obscureConfirmPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (value) {
                    // Only validate if new password has input
                    if (_newPasswordController.text.isNotEmpty) {
                      if (value == null || value.isEmpty) {
                        return 'accountSettings.errors.confirmPasswordRequired';
                      }
                      if (value != _newPasswordController.text) {
                        return 'accountSettings.errors.passwordsNotMatching';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String placeholder,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    List<String>? autofillHints,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(2, 6, 23, 0.02), offset: Offset(0, 2), blurRadius: 3)],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        autofillHints: autofillHints,
        validator: validator,
        cursorColor: AppColors.backgroundDark,
        decoration: InputDecoration(
          hintText: placeholder,
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          hintStyle: const AppTextStyle(
            color: AppColors.textLight,
            fontSize: 14,
            height: 1.7,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: const BorderSide(color: AppColors.borderPrimary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: const BorderSide(color: AppColors.borderPrimary),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: const BorderSide(color: AppColors.borderPrimary),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: const BorderSide(color: AppColors.borderPrimary),
          ),
          contentPadding: const EdgeInsets.all(16),
          suffixIcon: IconButton(
            color: AppColors.brandPrimary,
            icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off, color: AppColors.textLight),
            onPressed: onToggleVisibility,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, UserAccountState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          ElevatedButton(child: Text('Save Changes'), onPressed: () => _handleSubmit(context)),
          const SizedBox(height: 8),
          ElevatedButton(
            child: Text('Delete Account'),
            onPressed: () => _handleDeleteAccount(context),
          ),
        ],
      ),
    );
  }

  void _handleSubmit(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Get form values (only non-empty values)
    final name = _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : null;
    final email = _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null;
    final currentPassword = _currentPasswordController.text.trim().isNotEmpty
        ? _currentPasswordController.text.trim()
        : null;
    final newPassword = _newPasswordController.text.trim().isNotEmpty ? _newPasswordController.text.trim() : null;

    // Check if anything needs to be updated
    final hasProfileUpdate = name != null || email != null;
    final hasPasswordUpdate = currentPassword != null && newPassword != null;

    if (!hasProfileUpdate && !hasPasswordUpdate) {
      showAppToast(context, description: 'accountSettings.errors.noChanges');
      return;
    }

    // Unfocus all text fields
    FocusScope.of(context).unfocus();

    // Call cubit to handle update
    context.read<UserAccountCubit>().updateAccountSettings(
      name: name,
      email: email,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> _handleDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('accountSettings.deleteAccount.title'),
        content: Text('accountSettings.deleteAccount.message'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'accountSettings.deleteAccount.cancel',
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'delete',
              style: const AppTextStyle(color: AppColors.textError),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<UserAccountCubit>().deleteAccount();
    }
  }

  void _handleEvent(BuildContext context, UserAccountEvent event) {
    switch (event) {
      case UserAccountErrorEvent(:final exception):
        showAppToast(context, description: exception.getErrorMessage(), isError: true);
      case UserAccountSavedSuccessfully():
        // Clear password fields on success
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();

        showAppToast(context, description: 'accountSettings.errors.success');
      case UserAccountDeleted():
        // Show success message and navigate back
        showAppToast(context, description: 'accountSettings.deleteAccount.success');
        // Pop back to previous screen after account deletion
        Navigator.of(context).pop();
    }
  }
}
