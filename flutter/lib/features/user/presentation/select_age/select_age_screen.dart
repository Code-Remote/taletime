import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/theme/app_widget_themes.dart';
import 'package:taletime/features/user/presentation/select_age/select_age_cubit.dart';

class SelectAgeScreen extends StatelessWidget {
  const SelectAgeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SelectAgeCubit>(
        create: (_) => context.read<BlocFactory>().get<SelectAgeCubit>()
          ..initializeScreen(),
        child: const _SelectAgeScreen(),
      );
}

class _SelectAgeScreen extends StatelessWidget {
  const _SelectAgeScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocPresentationListener<SelectAgeCubit, SelectAgeEvent>(
      listener: _handleEvent,
      child: BlocBuilder<SelectAgeCubit, SelectAgeState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.colorScheme.background,
            body: SafeArea(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          const SizedBox(height: AppSpacing.xl),
                          // Title and mascot
                          Text(
                            'TaleTime',
                            style: theme.textTheme.displayLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Icon(
                            Icons.auto_stories_rounded,
                            size: 80,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'How old are you?',
                            style: theme.textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'This helps us show you the best stories!',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onBackground.withOpacity(0.7),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          // Age selection buttons with fade gradient
                          Expanded(
                            child: Stack(
                              children: [
                                // Scrollable age buttons
                                SingleChildScrollView(
                                  padding: EdgeInsets.only(
                                    bottom: state.selectedAgeGroup != null ? 120 : 0,
                                  ),
                                  child: Column(
                                    children: [
                                      _AgeSelectionButton(
                                        ageGroup: AgeGroup.young,
                                        isSelected: state.selectedAgeGroup == AgeGroup.young,
                                        onTap: () => context
                                            .read<SelectAgeCubit>()
                                            .handleAgeGroupSelected(AgeGroup.young),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      _AgeSelectionButton(
                                        ageGroup: AgeGroup.middle,
                                        isSelected: state.selectedAgeGroup == AgeGroup.middle,
                                        onTap: () => context
                                            .read<SelectAgeCubit>()
                                            .handleAgeGroupSelected(AgeGroup.middle),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      _AgeSelectionButton(
                                        ageGroup: AgeGroup.older,
                                        isSelected: state.selectedAgeGroup == AgeGroup.older,
                                        onTap: () => context
                                            .read<SelectAgeCubit>()
                                            .handleAgeGroupSelected(AgeGroup.older),
                                      ),
                                    ],
                                  ),
                                ),
                                // Gradient overlay and button
                                if (state.selectedAgeGroup != null)
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            theme.colorScheme.background.withOpacity(0.0),
                                            theme.colorScheme.background.withOpacity(0.8),
                                            theme.colorScheme.background,
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                        ),
                                      ),
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.xxl,
                                        bottom: AppSpacing.xl,
                                      ),
                                      child: FilledButton.icon(
                                        onPressed: state.isSaving
                                            ? null
                                            : () => context
                                                .read<SelectAgeCubit>()
                                                .handleContinueTap(),
                                        icon: state.isSaving
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(Icons.arrow_forward_rounded),
                                        label: Text(
                                          state.isSaving ? 'Saving...' : "Let's Start!",
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(double.infinity, 56),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(28),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, SelectAgeEvent event) {
    switch (event) {
      case SelectAgeErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      case SelectAgeNavigateToMainMenu():
        context.go('/main-menu');
    }
  }
}

class _AgeSelectionButton extends StatelessWidget {
  const _AgeSelectionButton({
    required this.ageGroup,
    required this.isSelected,
    required this.onTap,
  });

  final AgeGroup ageGroup;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    // Get emoji and description based on age group
    final (emoji, description) = switch (ageGroup) {
      AgeGroup.young => ('🧸', 'Simple stories with big pictures'),
      AgeGroup.middle => ('🦄', 'Fun adventures and magical tales'),
      AgeGroup.older => ('🚀', 'Epic quests and mysteries'),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        colors.primary,
                        colors.primaryVariant,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? colors.primary
                    : colors.primary.withOpacity(0.3),
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: colors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 40),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ageGroup.label,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: isSelected ? Colors.white : colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? Colors.white.withOpacity(0.9)
                              : theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}