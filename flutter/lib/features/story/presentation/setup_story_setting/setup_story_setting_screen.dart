import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/domain/entities/story_setting.dart';
import 'package:taletime/features/story/presentation/setup_story_setting/setup_story_setting_cubit.dart';

class SetupStorySettingScreen extends StatelessWidget {
  const SetupStorySettingScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SetupStorySettingCubit>(
        create: (_) => context.read<BlocFactory>().get<SetupStorySettingCubit>(),
        child: const _SetupStorySettingScreen(),
      );
}

class _SetupStorySettingScreen extends StatelessWidget {
  const _SetupStorySettingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocPresentationListener<SetupStorySettingCubit, SetupStorySettingEvent>(
      listener: _handleEvent,
      child: BlocBuilder<SetupStorySettingCubit, SetupStorySettingState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Choose Your World'),
              centerTitle: true,
            ),
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Where will your adventure happen?',
                            style: theme.textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Expanded(
                            child: _buildSettingsList(context, state),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _buildContinueButton(context, state),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context, SetupStorySettingState state) {
    if (state.availableSettings.isEmpty) {
      return const Center(
        child: Text('No settings available for your age group'),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.2,
      ),
      itemCount: state.availableSettings.length,
      itemBuilder: (context, index) {
        final setting = state.availableSettings[index];
        return _buildSettingCard(context, setting, state);
      },
    );
  }

  Widget _buildSettingCard(
    BuildContext context,
    StorySetting setting,
    SetupStorySettingState state,
  ) {
    final theme = Theme.of(context);
    final isSelected = state.selectedSetting?.id == setting.id;
    final cubit = context.read<SetupStorySettingCubit>();

    return GestureDetector(
      onTap: () => cubit.handleSettingSelected(setting),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.1)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                setting.icon,
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                setting.name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (setting.description != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  setting.description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context, SetupStorySettingState state) {
    final cubit = context.read<SetupStorySettingCubit>();
    final canContinue = state.selectedSetting != null;

    return ElevatedButton(
      onPressed: canContinue ? cubit.handleContinueTap : null,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      child: Text(
        canContinue ? 'Continue to Story Setup' : 'Select a Setting',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  void _handleEvent(BuildContext context, SetupStorySettingEvent event) {
    switch (event) {
      case SetupStorySettingEventError(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
      case SetupStorySettingEventNavigateToStoryLineSetup(:final setting):
        // Navigate to story line setup screen with the selected setting
        context.push('/story/setup-storyline', extra: setting);
    }
  }
}