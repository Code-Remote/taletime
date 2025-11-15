import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/widgets/loading_indicator.dart';
import 'package:taletime/core/theme/app_theme.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/setup_character/setup_character_cubit.dart';
import 'package:taletime/l10n/translation_service.dart';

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
    final appTheme = theme.extension<AppTheme>()!;
    final t = context.read<TranslationService>().t;

    return BlocPresentationListener<SetupCharacterCubit, SetupCharacterEvent>(
      listener: (context, event) => _handleEvent(context, event),
      child: BlocBuilder<SetupCharacterCubit, SetupCharacterState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(t('character.setup.title')),
              backgroundColor: appTheme.colors.primary,
            ),
            body: SafeArea(
              child: state.isLoading
                  ? const LoadingIndicator()
                  : SingleChildScrollView(
                      padding: EdgeInsets.all(appTheme.spacing.large),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildNameSection(context, state, appTheme, t),
                          SizedBox(height: appTheme.spacing.extraLarge),
                          _buildCharacterTypeSection(context, state, appTheme, t),
                          if (state.selectedType != null) ...[
                            SizedBox(height: appTheme.spacing.extraLarge),
                            _buildTraitsSection(context, state, appTheme, t),
                          ],
                          if (state.availableColors.isNotEmpty) ...[
                            SizedBox(height: appTheme.spacing.extraLarge),
                            _buildColorsSection(context, state, appTheme, t),
                          ],
                          SizedBox(height: appTheme.spacing.extraLarge * 2),
                          _buildGenerateButton(context, state, appTheme, t),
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
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('character.setup.hero_name'),
          style: appTheme.textStyles.heading,
        ),
        SizedBox(height: appTheme.spacing.medium),
        TextField(
          onChanged: context.read<SetupCharacterCubit>().handleCharacterNameChanged,
          decoration: InputDecoration(
            hintText: state.generatedNames.isNotEmpty
                ? state.generatedNames.first
                : t('character.setup.hero_name_hint'),
            filled: true,
            fillColor: appTheme.colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(appTheme.borderRadius.medium),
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
                              valueColor: AlwaysStoppedAnimation(appTheme.colors.primary),
                            ),
                          )
                        : Icon(Icons.refresh, color: appTheme.colors.primary),
                    onPressed: state.isGeneratingNames
                        ? null
                        : context.read<SetupCharacterCubit>().handleGenerateNamesTap,
                  )
                : null,
          ),
        ),
        if (state.generatedNames.isNotEmpty) ...[
          SizedBox(height: appTheme.spacing.small),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.generatedNames.length,
              separatorBuilder: (_, __) => SizedBox(width: appTheme.spacing.small),
              itemBuilder: (context, index) {
                final name = state.generatedNames[index];
                return ActionChip(
                  label: Text(name),
                  backgroundColor: appTheme.colors.surface,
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
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('character.setup.what_kind'),
          style: appTheme.textStyles.heading,
        ),
        SizedBox(height: appTheme.spacing.medium),
        Wrap(
          spacing: appTheme.spacing.medium,
          runSpacing: appTheme.spacing.medium,
          children: CharacterType.values.map((type) {
            final isSelected = state.selectedType == type;
            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(type.emoji),
                  SizedBox(width: appTheme.spacing.small),
                  Text(type.label),
                ],
              ),
              selected: isSelected,
              onSelected: (_) =>
                  context.read<SetupCharacterCubit>().handleCharacterTypeSelection(type),
              backgroundColor: appTheme.colors.surface,
              selectedColor: appTheme.colors.primaryLight,
              checkmarkColor: appTheme.colors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTraitsSection(
    BuildContext context,
    SetupCharacterState state,
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t('character.setup.hero_traits'),
                style: appTheme.textStyles.heading,
              ),
            ),
            Text(
              '${state.selectedTraits.length}/3',
              style: appTheme.textStyles.caption.copyWith(
                color: appTheme.colors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: appTheme.spacing.medium),
        Wrap(
          spacing: appTheme.spacing.small,
          runSpacing: appTheme.spacing.small,
          children: state.availableTraits.map((trait) {
            final isSelected = state.selectedTraits.contains(trait);
            return FilterChip(
              label: Text(trait),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleTraitToggle(trait),
              backgroundColor: appTheme.colors.surface,
              selectedColor: appTheme.colors.secondaryLight,
              checkmarkColor: appTheme.colors.secondary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorsSection(
    BuildContext context,
    SetupCharacterState state,
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t('character.setup.colors'),
                style: appTheme.textStyles.heading,
              ),
            ),
            Text(
              '${state.selectedColors.length}/2',
              style: appTheme.textStyles.caption.copyWith(
                color: appTheme.colors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: appTheme.spacing.medium),
        Wrap(
          spacing: appTheme.spacing.small,
          runSpacing: appTheme.spacing.small,
          children: state.availableColors.map((color) {
            final isSelected = state.selectedColors.contains(color);
            return FilterChip(
              label: Text(color),
              selected: isSelected,
              onSelected: (_) => context.read<SetupCharacterCubit>().handleColorToggle(color),
              backgroundColor: appTheme.colors.surface,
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
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return ElevatedButton(
      onPressed: state.canGenerate ? context.read<SetupCharacterCubit>().handleGenerateHeroTap : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: appTheme.colors.primary,
        padding: EdgeInsets.symmetric(vertical: appTheme.spacing.large),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appTheme.borderRadius.large),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            t('character.setup.generate_hero'),
            style: appTheme.textStyles.button.copyWith(
              color: appTheme.colors.onPrimary,
            ),
          ),
          SizedBox(width: appTheme.spacing.medium),
          Icon(
            Icons.arrow_forward,
            color: appTheme.colors.onPrimary,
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
        const ageGroup = AgeGroup.ages6to8; // Default for character setup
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