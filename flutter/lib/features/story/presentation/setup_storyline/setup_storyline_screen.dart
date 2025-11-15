import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/theme/app_text_styles.dart';
import 'package:taletime/core/widgets/app_button.dart';
import 'package:taletime/features/story/domain/entities/story_template.dart';
import 'package:taletime/features/story/presentation/setup_storyline/setup_storyline_cubit.dart';

class SetupStorylineScreen extends StatelessWidget {
  const SetupStorylineScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SetupStorylineCubit>(
        create: (context) {
          final cubit = context.read<BlocFactory>().get<SetupStorylineCubit>();
          cubit.handleInitialize();
          return cubit;
        },
        child: const _SetupStorylineScreen(),
      );
}

class _SetupStorylineScreen extends StatelessWidget {
  const _SetupStorylineScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocPresentationListener<SetupStorylineCubit, SetupStorylineEvent>(
      listener: _handleEvent,
      child: BlocBuilder<SetupStorylineCubit, SetupStorylineState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.colorScheme.background,
            appBar: AppBar(
              title: Text(
                'Create Your Story',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              elevation: 0,
            ),
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.selectedTemplate == null
                    ? const _EmptyState()
                    : _StoryTemplateView(
                        template: state.selectedTemplate!,
                        selectedKeywords: state.selectedKeywords,
                        generatedText: state.generatedText,
                      ),
            bottomNavigationBar: state.selectedTemplate != null && !state.isLoading
                ? _BottomBar(isReady: state.generatedText.isNotEmpty)
                : null,
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, SetupStorylineEvent event) {
    switch (event) {
      case SetupStorylineEventError(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      case SetupStorylineEventNavigateToStoryGeneration():
        // TODO: Navigate to story generation screen
        // context.go('/story/generate');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ready to generate your story!'),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
          ),
        );
      case SetupStorylineEventSavedSuccessfully():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved successfully')),
        );
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No story templates available',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Please check back later',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryTemplateView extends StatelessWidget {
  const _StoryTemplateView({
    required this.template,
    required this.selectedKeywords,
    required this.generatedText,
  });

  final StoryTemplate template;
  final Map<String, String> selectedKeywords;
  final String generatedText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Instructions
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Tap the colored words to change them!',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Story template with clickable keywords
          _TemplateText(
            template: template,
            selectedKeywords: selectedKeywords,
            onKeywordTap: (keyword) => _showKeywordSelector(context, keyword),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Generated story preview
          if (generatedText.isNotEmpty) ...[
            Text(
              'Your Story:',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: Text(
                generatedText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showKeywordSelector(BuildContext context, TemplateKeyword keyword) {
    final theme = Theme.of(context);
    final cubit = context.read<SetupStorylineCubit>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: theme.colorScheme.surface,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Title
            Text(
              'Choose ${keyword.display}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Options
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: keyword.options.map((option) {
                    final isSelected = selectedKeywords[keyword.key] == option;
                    return ChoiceChip(
                      label: Text(option),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          cubit.handleKeywordSelection(keyword.key, option);
                          Navigator.of(context).pop();
                        }
                      },
                      backgroundColor: theme.colorScheme.surfaceVariant,
                      selectedColor: theme.colorScheme.primaryContainer,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _TemplateText extends StatelessWidget {
  const _TemplateText({
    required this.template,
    required this.selectedKeywords,
    required this.onKeywordTap,
  });

  final StoryTemplate template;
  final Map<String, String> selectedKeywords;
  final Function(TemplateKeyword) onKeywordTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textParts = <InlineSpan>[];

    String remainingText = template.template;

    for (final keyword in template.keywords) {
      final keyPattern = '[${keyword.key}]';
      final index = remainingText.indexOf(keyPattern);

      if (index != -1) {
        // Add text before the keyword
        if (index > 0) {
          textParts.add(TextSpan(
            text: remainingText.substring(0, index),
            style: theme.textTheme.headlineSmall?.copyWith(
              height: 1.5,
            ),
          ));
        }

        // Add the clickable keyword
        final selectedValue = selectedKeywords[keyword.key] ?? keyword.options.first;
        textParts.add(WidgetSpan(
          child: GestureDetector(
            onTap: () => onKeywordTap(keyword),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.secondary,
                  width: 2,
                ),
              ),
              child: Text(
                selectedValue,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ));

        // Update remaining text
        remainingText = remainingText.substring(index + keyPattern.length);
      }
    }

    // Add any remaining text
    if (remainingText.isNotEmpty) {
      textParts.add(TextSpan(
        text: remainingText,
        style: theme.textTheme.headlineSmall?.copyWith(
          height: 1.5,
        ),
      ));
    }

    return RichText(
      text: TextSpan(children: textParts),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.isReady});

  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: AppButton(
          label: 'Start Adventure',
          onPressed: isReady
              ? () => context.read<SetupStorylineCubit>().handleStartAdventureTap()
              : null,
          icon: Icons.rocket_launch_outlined,
          isLoading: false,
        ),
      ),
    );
  }
}