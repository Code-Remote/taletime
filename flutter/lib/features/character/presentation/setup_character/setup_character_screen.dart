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

class _SetupCharacterScreen extends StatelessWidget {
  const _SetupCharacterScreen();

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
        TextField(
          onChanged: context.read<SetupCharacterCubit>().handleCharacterNameChanged,
          decoration: InputDecoration(
            hintText: state.generatedNames.isNotEmpty
                ? state.generatedNames.first
                : 'Enter a name for your character',
            filled: true,
            fillColor: colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium)),
              borderSide: BorderSide.none,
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
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.generatedNames.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final name = state.generatedNames[index];
                return ActionChip(
                  label: Text(name),
                  backgroundColor: colorScheme.surface,
                  onPressed: () =>
                      context.read<SetupCharacterCubit>().handleGeneratedNameSelection(name),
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
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What Kind of Hero?',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: CharacterType.values.map((type) {
            final isSelected = state.selectedType == type;
            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(type.emoji),
                  const SizedBox(width: AppSpacing.sm),
                  Text(type.label),
                ],
              ),
              selected: isSelected,
              onSelected: (_) =>
                  context.read<SetupCharacterCubit>().handleCharacterTypeSelection(type),
              backgroundColor: colorScheme.surface,
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.primary,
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
              label: Text(trait),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleTraitToggle(trait),
              backgroundColor: colorScheme.surface,
              selectedColor: colorScheme.secondaryContainer,
              checkmarkColor: colorScheme.secondary,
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
            return FilterChip(
              label: Text(color),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleColorToggle(color),
              backgroundColor: colorScheme.surface,
              selectedColor: _getColorFromString(color).withOpacity(0.3),
              checkmarkColor: _getColorFromString(color),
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
    return ElevatedButton(
      onPressed: state.canGenerate ? context.read<SetupCharacterCubit>().handleGenerateHeroTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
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
              color: colorScheme.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(
            Icons.arrow_forward,
            color: colorScheme.onPrimary,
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
      case NavigateToSelectCharacter(:final characterName, :final characterType, :final traits, :final colors):
        // Navigate to SelectCharacterScreen with parameters
        context.push('/character/select', extra: {
          'name': characterName,
          'type': characterType,
          'traits': traits,
          'colors': colors,
        });
    }
  }
}
