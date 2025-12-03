import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/widgets/loading_indicator.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_cubit.dart';
import 'package:taletime/l10n/app_localizations.dart';

class SetupCharacterScreen extends StatelessWidget {
  const SetupCharacterScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SetupCharacterCubit>(
        create: (context) => context.read<BlocFactory>().get<SetupCharacterCubit>()..init(),
        child: const _SetupCharacterScreen(),
      );
}

class _SetupCharacterScreen extends StatefulWidget {
  const _SetupCharacterScreen();

  @override
  State<_SetupCharacterScreen> createState() => _SetupCharacterScreenState();
}

class _SetupCharacterScreenState extends State<_SetupCharacterScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Evert');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const ageGroup = AgeGroup.middle; // Default for character setup

    return BlocPresentationListener<SetupCharacterCubit, SetupCharacterEvent>(
      listener: (context, event) => _handleEvent(context, event),
      child: BlocBuilder<SetupCharacterCubit, SetupCharacterState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Create Your Character'),
            ),
            body: SafeArea(
              child: state.isLoading
                  ? const LoadingIndicator()
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildNameSection(context, state, theme, ageGroup),
                          const SizedBox(height: AppSpacing.xxl),
                          _buildCharacterTypeSection(context, state, theme, ageGroup),
                          if (state.selectedType != null) ...[
                            const SizedBox(height: AppSpacing.xxl),
                            _buildTraitsSection(context, state, theme, ageGroup),
                          ],
                          if (state.availableColors.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xxl),
                            _buildColorsSection(context, state, theme, ageGroup),
                          ],
                          const SizedBox(height: AppSpacing.xxl * 2),
                          if (state.hasGeneratedHero || state.isGeneratingHero)
                            _buildHeroImageSection(context, state, theme, ageGroup)
                          else
                            _buildGenerateButton(context, state, theme, ageGroup),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNameSection(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
    
  ) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Hero''s Name',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _nameController,
          onChanged: context.read<SetupCharacterCubit>().handleCharacterNameChanged,
          decoration: InputDecoration(
            hintText: state.generatedNames.isNotEmpty
                ? state.generatedNames.first
                : 'Enter a name for your character',
            filled: true,
            fillColor: colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
              borderSide: BorderSide(color: colorScheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
              borderSide: BorderSide(color: colorScheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
              borderSide: BorderSide(color: colorScheme.primary, width: 2),
            ),
            suffixIcon: state.selectedType != null && state.selectedTraits.isNotEmpty
                ? IconButton(
                    icon: state.isGeneratingNames
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                            ),
                          )
                        : Icon(Icons.refresh, color: colorScheme.primary),
                    onPressed: state.isGeneratingNames
                        ? null
                        : context.read<SetupCharacterCubit>().handleGenerateNamesTap,
                  )
                : null,
          ),
        ),
        if (state.generatedNames.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.generatedNames.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final name = state.generatedNames[index];
                return ActionChip(
                  label: Text(
                    name,
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  side: BorderSide(color: colorScheme.outline),
                  onPressed: () {
                      _nameController.text = name;
                      context.read<SetupCharacterCubit>().handleGeneratedNameSelection(name);
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCharacterTypeSection(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What Kind of Hero?',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.0,
          children: CharacterType.values.map((type) {
            final isSelected = state.selectedType == type;
            return _CharacterTypeCard(
              type: type,
              isSelected: isSelected,
              onTap: () => context.read<SetupCharacterCubit>().handleCharacterTypeSelection(type),
              theme: theme,
              ageGroup: ageGroup,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTraitsSection(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
    
  ) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Choose Your Hero''s Traits',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            Text(
              '${state.selectedTraits.length}/3',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: state.availableTraits.map((trait) {
            final isSelected = state.selectedTraits.contains(trait);
            return FilterChip(
              label: Text(
                trait,
                style: TextStyle(
                  color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurface,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleTraitToggle(trait),
              backgroundColor: colorScheme.surfaceContainerHighest,
              selectedColor: colorScheme.secondaryContainer,
              checkmarkColor: colorScheme.secondary,
              side: BorderSide(
                color: isSelected ? colorScheme.secondary : colorScheme.outline,
                width: isSelected ? 2 : 1,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorsSection(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
    
  ) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Choose Colors',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            Text(
              '${state.selectedColors.length}/2',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: state.availableColors.map((color) {
            final isSelected = state.selectedColors.contains(color);
            final chipColor = _getColorFromString(color);
            return FilterChip(
              label: Text(
                color,
                style: TextStyle(
                  color: isSelected ? chipColor.computeLuminance() > 0.5 ? Colors.black : Colors.white : colorScheme.onSurface,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleColorToggle(color),
              backgroundColor: colorScheme.surfaceContainerHighest,
              selectedColor: chipColor.withOpacity(0.4),
              checkmarkColor: chipColor.computeLuminance() > 0.5 ? Colors.black : chipColor,
              side: BorderSide(
                color: isSelected ? chipColor : colorScheme.outline,
                width: isSelected ? 2 : 1,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenerateButton(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    final colorScheme = theme.colorScheme;
    final isEnabled = state.canGenerate;
    return ElevatedButton(
      onPressed: isEnabled ? context.read<SetupCharacterCubit>().handleGenerateHeroTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: colorScheme.primary.withOpacity(0.4),
        disabledForegroundColor: colorScheme.onPrimary.withOpacity(0.6),
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.large)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Generate My Hero',
            style: theme.textTheme.labelLarge?.copyWith(
              color: isEnabled ? colorScheme.onPrimary : colorScheme.onPrimary.withOpacity(0.6),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(
            Icons.auto_awesome,
            color: isEnabled ? colorScheme.onPrimary : colorScheme.onPrimary.withOpacity(0.6),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImageSection(
    BuildContext context,
    SetupCharacterState state,
    ThemeData theme,
    AgeGroup ageGroup,
  ) {
    final colorScheme = theme.colorScheme;
    final borderRadius = BorderRadius.circular(
      AppSpacing.borderRadius(ageGroup, size: RadiusSize.large),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your Hero',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        // Hero image container
        Container(
          height: 300,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: colorScheme.outline,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 2,
            ),
            child: state.isGeneratingHero
                ? Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Creating your hero...',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : _buildHeroImage(state.generatedHeroImage!, colorScheme, state),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Reload button
        OutlinedButton.icon(
          onPressed: state.isGeneratingHero
              ? null
              : context.read<SetupCharacterCubit>().handleRegenerateHeroTap,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            side: BorderSide(color: colorScheme.primary, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium),
              ),
            ),
          ),
          icon: Icon(Icons.refresh, color: colorScheme.primary),
          label: Text(
            'Generate New Hero',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Confirm button
        ElevatedButton(
          onPressed: state.isGeneratingHero || !state.hasGeneratedHero
              ? null
              : context.read<SetupCharacterCubit>().handleConfirmHeroTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSpacing.borderRadius(ageGroup, size: RadiusSize.large),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Continue with this Hero',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(Icons.arrow_forward, color: colorScheme.onPrimary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage(String imageData, ColorScheme colorScheme, SetupCharacterState state) {
    // Check if it's an SVG data URI (fallback) - can't display with Image.memory
    if (imageData.startsWith('data:image/svg')) {
      // Use the character type's asset image as fallback
      return Image.asset(
        state.selectedType?.imagePath ?? 'assets/sampe_characters/wizard.jpeg',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage(colorScheme, state);
        },
      );
    }

    // Remove data URL prefix if present for base64 images
    final base64Data = imageData.startsWith('data:')
        ? imageData.split(',').last
        : imageData;

    try {
      final bytes = base64Decode(base64Data);
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage(colorScheme, state);
        },
      );
    } catch (e) {
      return _buildPlaceholderImage(colorScheme, state);
    }
  }

  Widget _buildPlaceholderImage(ColorScheme colorScheme, SetupCharacterState state) {
    return Container(
      color: colorScheme.primaryContainer,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            state.selectedType?.emoji ?? '🦸',
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 16),
          Text(
            state.characterName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'purple':
        return Colors.purple;
      case 'orange':
        return Colors.orange;
      case 'pink':
        return Colors.pink;
      case 'brown':
        return Colors.brown;
      case 'grey':
      case 'gray':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  void _handleEvent(BuildContext context, SetupCharacterEvent event) {
    switch (event) {
      case SetupCharacterErrorEvent(:final exception):
        const ageGroup = AgeGroup.middle; // Default for character setup
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage(ageGroup: ageGroup))),
        );
      case NavigateToSelectCharacter(:final characterName, :final characterType, :final traits, :final colors, :final heroImage):
        // Navigate to SelectCharacterScreen with parameters
        context.push('/character/select', extra: {
          'name': characterName,
          'type': characterType,
          'traits': traits,
          'colors': colors,
          'heroImage': heroImage,
        });
    }
  }
}

/// Character type selection card with image
class _CharacterTypeCard extends StatelessWidget {
  const _CharacterTypeCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
    required this.theme,
    required this.ageGroup,
  });

  final CharacterType type;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;
  final AgeGroup ageGroup;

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
          borderRadius: borderRadius,
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            AppSpacing.borderRadius(ageGroup, size: RadiusSize.large) - 1,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Character type image
              Image.asset(
                type.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: colorScheme.primaryContainer,
                    child: Center(
                      child: Text(
                        type.emoji,
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                  );
                },
              ),
              // Gradient overlay for text readability
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Text(
                    type.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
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
                          color: Colors.black.withValues(alpha: 0.3),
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
}
