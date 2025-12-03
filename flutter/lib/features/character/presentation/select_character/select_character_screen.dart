import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/widgets/age_aware_loading_widget.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_cubit.dart';

class SelectCharacterScreen extends StatelessWidget {
  const SelectCharacterScreen({
    required this.characterName,
    required this.characterType,
    required this.traits,
    required this.colors,
    super.key,
  });

  final String characterName;
  final CharacterType characterType;
  final List<String> traits;
  final List<String> colors;

  @override
  Widget build(BuildContext context) => BlocProvider<SelectCharacterCubit>(
        create: (context) => context.read<BlocFactory>().get<SelectCharacterCubit>()
          ..init(
            characterName: characterName,
            characterType: characterType,
            traits: traits,
            colors: colors,
          ),
        child: const _SelectCharacterScreen(),
      );
}

class _SelectCharacterScreen extends StatelessWidget {
  const _SelectCharacterScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const ageGroup = AgeGroup.middle; // Default for character selection

    return BlocPresentationListener<SelectCharacterCubit, SelectCharacterEvent>(
      listener: (context, event) => _handleEvent(context, event),
      child: BlocBuilder<SelectCharacterCubit, SelectCharacterState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: colorScheme.surface,
            appBar: AppBar(
              title: Text('Select Character'),
              elevation: 0,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // Header section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.large)),
                        bottomRight: Radius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.large)),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Choose your character',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Pick the image that looks most like your character',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Character grid or loading indicator
                  Expanded(
                    child: state.isGenerating
                        ? _buildGeneratingView(context, state, theme, ageGroup)
                        : state.generatedCharacters.isEmpty
                            ? _buildEmptyView(context, theme, ageGroup)
                            : _buildCharacterGrid(context, state, theme, ageGroup),
                  ),

                  // Bottom action buttons
                  _buildBottomActions(context, state, theme, ageGroup),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGeneratingView(
    BuildContext context,
    SelectCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AgeAwareLoadingWidget(
          ageGroup: ageGroup,
          size: 80,
          message: 'Generating character images...',
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: Text(
            '${state.generatedCharacters.length} / 8 characters generated',
            style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyView(
    BuildContext context,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    final colorScheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 64,
            color: colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'No characters available',
            style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () => context.read<SelectCharacterCubit>().handleGenerateCharacters(),
            icon: const Icon(Icons.refresh),
            label: Text('Generate Characters'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterGrid(
    BuildContext context,
    SelectCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
        ),
        itemCount: state.generatedCharacters.length,
        itemBuilder: (context, index) {
          final character = state.generatedCharacters[index];
          final isSelected = state.selectedCharacterIndex == index;

          return _CharacterCard(
            character: character,
            isSelected: isSelected,
            onTap: () => context.read<SelectCharacterCubit>().handleCharacterTap(index),
            theme: theme,
            ageGroup: ageGroup,
            index: index,
          );
        },
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    SelectCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Regenerate button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: state.isGenerating
                  ? null
                  : () => context.read<SelectCharacterCubit>().handleRegenerateTap(),
              icon: const Icon(Icons.refresh),
              label: Text('Regenerate'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Confirm button
          Expanded(
            child: ElevatedButton(
              onPressed: state.selectedCharacterIndex != null && !state.isLoading
                  ? () => context.read<SelectCharacterCubit>().handleConfirmSelectionTap()
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.secondary,
                foregroundColor: colorScheme.onSecondary,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
                ),
              ),
              child: state.isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(colorScheme.onSecondary),
                      ),
                    )
                  : Text('Confirm Selection'),
            ),
          ),
        ],
      ),
    );
  }

  void _handleEvent(BuildContext context, SelectCharacterEvent event) {
    final colorScheme = Theme.of(context).colorScheme;
    const ageGroup = AgeGroup.middle; // Default for character generation

    switch (event) {
      case SelectCharacterErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage(ageGroup: ageGroup)),
            backgroundColor: colorScheme.error,
          ),
        );

      case CharacterSelectedSuccessfully(:final character):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Character saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );

      case NavigateToStorySetup(:final character):
        // Navigate to story setup with selected character
        // TODO: Update route when story setup screen is implemented
        context.go('/story/setup', extra: {'character': character});
    }
  }
}

/// Individual character card widget
class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.character,
    required this.isSelected,
    required this.onTap,
    required this.theme,
    required this.ageGroup,
    required this.index,
  });

  final CharacterEntity character;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;
  final AgeGroup ageGroup;
  final int index;

  /// Sample images mapped by index for variety
  static const List<String> _sampleImages = [
    'assets/sampe_characters/dragon.jpeg',
    'assets/sampe_characters/lion.jpeg',
    'assets/sampe_characters/pirate.jpeg',
    'assets/sampe_characters/wizard.jpeg',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = theme.colorScheme;
    final borderRadius = BorderRadius.circular(
      AppSpacing.borderRadius(ageGroup, size: RadiusSize.large),
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: colorScheme.primary.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius.copyWith(
            topLeft: Radius.circular(
              AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 1,
            ),
            topRight: Radius.circular(
              AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 1,
            ),
            bottomLeft: Radius.circular(
              AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 1,
            ),
            bottomRight: Radius.circular(
              AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 1,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Character image
              character.imageUrl != null
                  ? Image.network(
                      character.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
              // Selection checkmark
              if (isSelected)
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.check,
                      color: colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    // Use sample images cycling through the available ones
    final sampleImagePath = _sampleImages[index % _sampleImages.length];
    return Image.asset(
      sampleImagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to emoji if image fails to load
        return Container(
          color: theme.colorScheme.primaryContainer,
          child: Center(
            child: Text(
              character.type.emoji,
              style: const TextStyle(fontSize: 48),
            ),
          ),
        );
      },
    );
  }
}
