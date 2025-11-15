import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/domain/entities/age_group.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/widgets/age_aware_loading_widget.dart';
import 'package:taletime/core/theme/theme.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_cubit.dart';
import 'package:taletime/l10n/translation_service.dart';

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
    final appTheme = theme.extension<AppTheme>()!;
    final t = context.read<TranslationService>().t;

    return BlocPresentationListener<SelectCharacterCubit, SelectCharacterEvent>(
      listener: (context, event) => _handleEvent(context, event),
      child: BlocBuilder<SelectCharacterCubit, SelectCharacterState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: appTheme.colors.background,
            appBar: AppBar(
              title: Text(t('character.select.title')),
              backgroundColor: appTheme.colors.primary,
              foregroundColor: appTheme.colors.onPrimary,
              elevation: 0,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // Header section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(appTheme.spacing.large),
                    decoration: BoxDecoration(
                      color: appTheme.colors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(appTheme.cornerRadius.large),
                        bottomRight: Radius.circular(appTheme.cornerRadius.large),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          t('character.select.subtitle'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: appTheme.colors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: appTheme.spacing.small),
                        Text(
                          t('character.select.instruction'),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: appTheme.colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Character grid or loading indicator
                  Expanded(
                    child: state.isGenerating
                        ? _buildGeneratingView(context, state, appTheme, t)
                        : state.generatedCharacters.isEmpty
                            ? _buildEmptyView(context, appTheme, t)
                            : _buildCharacterGrid(context, state, appTheme),
                  ),

                  // Bottom action buttons
                  _buildBottomActions(context, state, appTheme, t),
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
    AppTheme appTheme,
    String Function(String) t,
  ) {
    // Use middle age group (6-8) as default for character generation
    const ageGroup = AgeGroup.ages6to8;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AgeAwareLoadingWidget(
          ageGroup: ageGroup,
          size: 80,
          message: t('character.select.generating'),
        ),
        SizedBox(height: AppSpacing.lg),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AgeGroupColors.getPrimaryColor(ageGroup, context).withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: Text(
            '${state.generatedCharacters.length} / 8 ${t("character.select.charactersGenerated")}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AgeGroupColors.getPrimaryColor(ageGroup, context),
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyView(
    BuildContext context,
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 64,
            color: appTheme.colors.primary,
          ),
          SizedBox(height: appTheme.spacing.large),
          Text(
            t('character.select.empty'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: appTheme.colors.textPrimary,
                ),
          ),
          SizedBox(height: appTheme.spacing.medium),
          ElevatedButton.icon(
            onPressed: () => context.read<SelectCharacterCubit>().handleGenerateCharacters(),
            icon: const Icon(Icons.refresh),
            label: Text(t('character.select.generate')),
            style: ElevatedButton.styleFrom(
              backgroundColor: appTheme.colors.primary,
              foregroundColor: appTheme.colors.onPrimary,
              padding: EdgeInsets.symmetric(
                horizontal: appTheme.spacing.extraLarge,
                vertical: appTheme.spacing.medium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(appTheme.cornerRadius.medium),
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
    AppTheme appTheme,
  ) {
    return Padding(
      padding: EdgeInsets.all(appTheme.spacing.medium),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: appTheme.spacing.medium,
          mainAxisSpacing: appTheme.spacing.medium,
        ),
        itemCount: state.generatedCharacters.length,
        itemBuilder: (context, index) {
          final character = state.generatedCharacters[index];
          final isSelected = state.selectedCharacterIndex == index;

          return _CharacterCard(
            character: character,
            isSelected: isSelected,
            onTap: () => context.read<SelectCharacterCubit>().handleCharacterTap(index),
            appTheme: appTheme,
          );
        },
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    SelectCharacterState state,
    AppTheme appTheme,
    String Function(String) t,
  ) {
    return Container(
      padding: EdgeInsets.all(appTheme.spacing.large),
      decoration: BoxDecoration(
        color: appTheme.colors.surface,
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
              label: Text(t('character.select.regenerate')),
              style: OutlinedButton.styleFrom(
                foregroundColor: appTheme.colors.primary,
                side: BorderSide(color: appTheme.colors.primary),
                padding: EdgeInsets.symmetric(vertical: appTheme.spacing.medium),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(appTheme.cornerRadius.medium),
                ),
              ),
            ),
          ),
          SizedBox(width: appTheme.spacing.medium),
          // Confirm button
          Expanded(
            child: ElevatedButton(
              onPressed: state.selectedCharacterIndex != null && !state.isLoading
                  ? () => context.read<SelectCharacterCubit>().handleConfirmSelectionTap()
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: appTheme.colors.secondary,
                foregroundColor: appTheme.colors.onSecondary,
                padding: EdgeInsets.symmetric(vertical: appTheme.spacing.medium),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(appTheme.cornerRadius.medium),
                ),
              ),
              child: state.isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(appTheme.colors.onSecondary),
                      ),
                    )
                  : Text(t('character.select.confirm')),
            ),
          ),
        ],
      ),
    );
  }

  void _handleEvent(BuildContext context, SelectCharacterEvent event) {
    final t = context.read<TranslationService>().t;
    const ageGroup = AgeGroup.ages6to8; // Default for character generation

    switch (event) {
      case SelectCharacterErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage(ageGroup: ageGroup)),
            backgroundColor: Theme.of(context).extension<AppTheme>()!.colors.error,
          ),
        );

      case CharacterSelectedSuccessfully(:final character):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t('character.select.saved_success')),
            backgroundColor: Theme.of(context).extension<AppTheme>()!.colors.success,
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
    required this.appTheme,
  });

  final CharacterEntity character;
  final bool isSelected;
  final VoidCallback onTap;
  final AppTheme appTheme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? appTheme.colors.primaryContainer
              : appTheme.colors.surface,
          borderRadius: BorderRadius.circular(appTheme.cornerRadius.large),
          border: Border.all(
            color: isSelected
                ? appTheme.colors.primary
                : appTheme.colors.outline,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: appTheme.colors.primary.withOpacity(0.3),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Character image
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(appTheme.cornerRadius.large - 1),
                ),
                child: character.imageUrl != null
                    ? Image.network(
                        character.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaceholder(context),
                      )
                    : _buildPlaceholder(context),
              ),
            ),
            // Character info
            Container(
              padding: EdgeInsets.all(appTheme.spacing.small),
              decoration: BoxDecoration(
                color: isSelected
                    ? appTheme.colors.primary
                    : appTheme.colors.surface,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(appTheme.cornerRadius.large - 1),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    character.name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: isSelected
                              ? appTheme.colors.onPrimary
                              : appTheme.colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isSelected) ...[
                    SizedBox(height: appTheme.spacing.extraSmall),
                    Icon(
                      Icons.check_circle,
                      color: appTheme.colors.onPrimary,
                      size: 20,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: appTheme.colors.primaryContainer,
      child: Center(
        child: Text(
          character.type.emoji,
          style: const TextStyle(fontSize: 48),
        ),
      ),
    );
  }
}