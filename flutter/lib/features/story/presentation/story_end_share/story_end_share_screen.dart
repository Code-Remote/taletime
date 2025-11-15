import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_animations.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/theme/app_text_styles.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/presentation/story_end_share/story_end_share_cubit.dart';
import 'package:taletime/features/story/presentation/story_end_share/widgets/celebration_animation.dart';

class StoryEndShareScreen extends StatelessWidget {
  const StoryEndShareScreen({
    required this.story,
    super.key,
  });

  final Story story;

  @override
  Widget build(BuildContext context) => BlocProvider<StoryEndShareCubit>(
        create: (_) => context.read<BlocFactory>().getWithParam<StoryEndShareCubit, Story>(story),
        child: const _StoryEndShareScreen(),
      );
}

class _StoryEndShareScreen extends StatefulWidget {
  const _StoryEndShareScreen();

  @override
  State<_StoryEndShareScreen> createState() => _StoryEndShareScreenState();
}

class _StoryEndShareScreenState extends State<_StoryEndShareScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _celebrationController;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: AppAnimations.celebrationDuration(AgeGroup.middle),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<StoryEndShareCubit, StoryEndShareEvent>(
      listener: _handleEvent,
      child: BlocBuilder<StoryEndShareCubit, StoryEndShareState>(
        builder: (context, state) {
          final story = state.story;
          if (story == null) {
            return const Scaffold(
              body: Center(child: Text('No story found')),
            );
          }

          final ageGroup = story.ageGroup;
          final colors = ageGroup.colors;
          final lastPage = story.pages.isNotEmpty ? story.pages.last : null;

          return Scaffold(
            backgroundColor: colors.background,
            body: Stack(
              children: [
                SafeArea(
                  child: SingleChildScrollView(
                    padding: AppSpacing.screenPadding(ageGroup),
                    child: Column(
                      children: [
                        SizedBox(height: AppSpacing.xl),

                        // Title with celebration
                        _buildTitle(ageGroup, colors),

                        SizedBox(height: AppSpacing.lg),

                        // Final story image
                        if (lastPage?.imageUrl != null)
                          _buildStoryImage(lastPage!.imageUrl!, ageGroup, colors),

                        SizedBox(height: AppSpacing.lg),

                        // Story completed message
                        _buildCompletionMessage(story, ageGroup, colors),

                        SizedBox(height: AppSpacing.xl),

                        // Action buttons
                        _buildActionButtons(context, state, ageGroup, colors),

                        SizedBox(height: AppSpacing.lg),

                        // Navigation buttons
                        _buildNavigationButtons(context, ageGroup, colors),
                      ],
                    ),
                  ),
                ),

                // Celebration animation overlay
                CelebrationAnimation(
                  controller: _celebrationController,
                  ageGroup: ageGroup,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTitle(AgeGroup ageGroup, AgeGroupColors colors) {
    return Text(
      'The End! 🎉',
      style: AppTextStyles.displayLarge(ageGroup).copyWith(
        color: colors.primary,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStoryImage(String imageUrl, AgeGroup ageGroup, AgeGroupColors colors) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: AppSpacing.elevation(ageGroup, level: ElevationLevel.high),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup)),
        child: Image.network(
          imageUrl,
          height: 300,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            height: 300,
            color: colors.surface,
            child: Icon(
              Icons.image_not_supported,
              size: AppSpacing.iconSize(ageGroup, type: IconSizeType.xlarge),
              color: colors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionMessage(Story story, AgeGroup ageGroup, AgeGroupColors colors) {
    return Container(
      padding: AppSpacing.cardPadding(ageGroup),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup)),
      ),
      child: Column(
        children: [
          Text(
            'Great job, ${story.character.name}!',
            style: AppTextStyles.headlineMedium(ageGroup).copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'You completed an amazing adventure!',
            style: AppTextStyles.bodyLarge(ageGroup).copyWith(
              color: colors.onBackground,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    StoryEndShareState state,
    AgeGroup ageGroup,
    AgeGroupColors colors,
  ) {
    return Column(
      children: [
        // Save button
        if (!state.isSaved)
          _buildButton(
            context: context,
            onPressed: state.isSaving
                ? null
                : () => context.read<StoryEndShareCubit>().handleSaveStoryTap(),
            icon: state.isSaving ? Icons.hourglass_empty : Icons.save,
            label: state.isSaving ? 'Saving...' : 'Save Story',
            ageGroup: ageGroup,
            colors: colors,
            isPrimary: true,
          )
        else
          _buildButton(
            context: context,
            onPressed: null,
            icon: Icons.check_circle,
            label: 'Story Saved!',
            ageGroup: ageGroup,
            colors: colors,
            isPrimary: false,
          ),

        SizedBox(height: AppSpacing.md),

        // Share button
        _buildButton(
          context: context,
          onPressed: state.isSharing
              ? null
              : () => context.read<StoryEndShareCubit>().handleShareStoryTap(),
          icon: state.isSharing ? Icons.hourglass_empty : Icons.share,
          label: state.isSharing ? 'Sharing...' : 'Share Story',
          ageGroup: ageGroup,
          colors: colors,
          isPrimary: false,
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(
    BuildContext context,
    AgeGroup ageGroup,
    AgeGroupColors colors,
  ) {
    return Column(
      children: [
        _buildButton(
          context: context,
          onPressed: () => context.read<StoryEndShareCubit>().handleNewStoryTap(),
          icon: Icons.auto_stories,
          label: 'New Story',
          ageGroup: ageGroup,
          colors: colors,
          isPrimary: false,
        ),
        SizedBox(height: AppSpacing.md),
        _buildButton(
          context: context,
          onPressed: () => context.read<StoryEndShareCubit>().handleMainMenuTap(),
          icon: Icons.home,
          label: 'Main Menu',
          ageGroup: ageGroup,
          colors: colors,
          isPrimary: false,
        ),
      ],
    );
  }

  Widget _buildButton({
    required BuildContext context,
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required AgeGroup ageGroup,
    required AgeGroupColors colors,
    required bool isPrimary,
  }) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.minTouchTarget,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: AppSpacing.iconSize(ageGroup)),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? colors.primary : colors.secondary,
          foregroundColor: isPrimary ? colors.onPrimary : colors.onSecondary,
          disabledBackgroundColor: colors.surface,
          disabledForegroundColor: colors.onSurface.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadius(ageGroup)),
          ),
        ),
      ),
    );
  }

  void _handleEvent(BuildContext context, StoryEndShareEvent event) {
    switch (event) {
      case StoryEndShareErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage()),
            backgroundColor: AgeGroup.middle.colors.error,
          ),
        );
      case StoryEndShareSavedSuccessfully():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Story saved successfully! 🎉'),
            backgroundColor: AgeGroup.middle.colors.success,
          ),
        );
      case StoryEndShareSharedSuccessfully():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Story shared! 📤'),
            backgroundColor: AgeGroup.middle.colors.info,
          ),
        );
      case StoryEndShareNavigateToMainMenu():
        // TODO: Navigate to main menu
        Navigator.of(context).popUntil((route) => route.isFirst);
      case StoryEndShareNavigateToNewStory():
        // TODO: Navigate to character setup
        Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}