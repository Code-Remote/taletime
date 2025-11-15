import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_text_styles.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_cubit.dart';
import 'package:taletime/features/story/presentation/story_tale/widgets/story_event_widget.dart';
import 'package:taletime/features/story/presentation/story_tale/widgets/story_page_widget.dart';

class StoryTaleScreen extends StatelessWidget {
  const StoryTaleScreen({
    super.key,
    this.storyId,
    this.ageGroup = AgeGroup.middle,
  });

  final String? storyId;
  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) => BlocProvider<StoryTaleCubit>(
        create: (context) {
          final cubit = context.read<BlocFactory>().get<StoryTaleCubit>();
          if (storyId != null) {
            cubit.handleLoadStory(storyId!);
          }
          return cubit;
        },
        child: _StoryTaleScreen(ageGroup: ageGroup),
      );
}

class _StoryTaleScreen extends StatelessWidget {
  const _StoryTaleScreen({required this.ageGroup});

  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final colors = ageGroup.colors;

    return BlocPresentationListener<StoryTaleCubit, StoryTaleEvent>(
      listener: _handleEvent,
      child: BlocBuilder<StoryTaleCubit, StoryTaleState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              title: Text(
                'Story Time',
                style: AppTextStyles.createTextTheme(ageGroup).headlineMedium?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
              actions: [
                if (state.story != null)
                  IconButton(
                    icon: Icon(
                      state.isTextVisible ? Icons.visibility_off : Icons.visibility,
                      color: colors.onPrimary,
                    ),
                    onPressed: context.read<StoryTaleCubit>().handleTextToggleTap,
                    tooltip: state.isTextVisible ? 'Hide text' : 'Show text',
                  ),
              ],
            ),
            body: _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, StoryTaleState state) {
    // Loading state
    if (state.isLoading && state.story == null) {
      return _buildLoading();
    }

    // Error state
    if (state.hasError && state.story == null) {
      return _buildError(context, state);
    }

    // No story state
    if (state.story == null) {
      return _buildNoStory(context);
    }

    // Story display
    return _buildStoryDisplay(context, state);
  }

  Widget _buildLoading() {
    final colors = ageGroup.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: colors.primary,
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Loading your story...',
            style: AppTextStyles.createTextTheme(ageGroup).bodyLarge?.copyWith(
              color: colors.onBackground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, StoryTaleState state) {
    final colors = ageGroup.colors;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: colors.error,
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              'Oops! Something went wrong',
              style: AppTextStyles.createTextTheme(ageGroup).headlineSmall?.copyWith(
                color: colors.onBackground,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              state.exception?.getErrorMessage() ?? 'Could not load story',
              style: AppTextStyles.createTextTheme(ageGroup).bodyMedium?.copyWith(
                color: colors.onBackground,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              child: Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoStory(BuildContext context) {
    final colors = ageGroup.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.book_outlined,
            size: 64,
            color: colors.primary,
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'No story loaded',
            style: AppTextStyles.createTextTheme(ageGroup).headlineSmall?.copyWith(
              color: colors.onBackground,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
            ),
            child: Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryDisplay(BuildContext context, StoryTaleState state) {
    final currentPage = state.currentPage;

    if (currentPage == null) {
      return _buildNoStory(context);
    }

    return Stack(
      children: [
        // Main story page content
        Column(
          children: [
            // Page indicator
            _buildPageIndicator(state),

            // Story content with page flip animation
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: _buildPageTransition,
                layoutBuilder: _buildPageLayout,
                switchInCurve: Curves.easeInOut,
                switchOutCurve: Curves.easeInOut,
                child: Container(
                  // Key is essential for AnimatedSwitcher to detect changes
                  key: ValueKey(state.currentPageIndex),
                  child: state.isCurrentPageEvent
                      ? StoryEventWidget(
                          page: currentPage,
                          ageGroup: ageGroup,
                          onChoiceSelected: (index) =>
                              context.read<StoryTaleCubit>().handleChoiceSelected(index),
                        )
                      : StoryPageWidget(
                          page: currentPage,
                          ageGroup: ageGroup,
                          isTextVisible: state.isTextVisible,
                        ),
                ),
              ),
            ),

            // Navigation buttons
            _buildNavigationButtons(context, state),
          ],
        ),

        // Loading overlay when generating images
        if (state.isGeneratingImage)
          Container(
            color: AppColors.darkOverlay(0.54),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: ageGroup.colors.primary,
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'Creating magic...',
                    style: AppTextStyles.createTextTheme(ageGroup).bodyLarge?.copyWith(
                      color: AppColors.lightTextOverlay(),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Loading overlay when regenerating story from choice
        if (state.isRegeneratingStory)
          Container(
            color: AppColors.darkOverlay(0.87),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: ageGroup.colors.primary,
                    strokeWidth: 5,
                  ),
                  SizedBox(height: AppSpacing.xl),
                  Text(
                    'Weaving your choice into the story...',
                    style: AppTextStyles.createTextTheme(ageGroup).headlineSmall?.copyWith(
                      color: AppColors.lightTextOverlay(),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'This may take a moment',
                    style: AppTextStyles.createTextTheme(ageGroup).bodyMedium?.copyWith(
                      color: AppColors.lightTextOverlay(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPageIndicator(StoryTaleState state) {
    final colors = ageGroup.colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: colors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            state.pageNumberingText,
            style: AppTextStyles.pageIndicator(ageGroup).copyWith(
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(BuildContext context, StoryTaleState state) {
    final colors = ageGroup.colors;
    final cubit = context.read<StoryTaleCubit>();

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Previous button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: state.canGoPrevious ? cubit.handlePreviousPageTap : null,
              icon: const Icon(Icons.arrow_back),
              label: Text('Previous'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.secondary,
                foregroundColor: colors.onSecondary,
                disabledBackgroundColor: colors.divider,
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ),

          SizedBox(width: AppSpacing.md),

          // Next button or Complete button
          Expanded(
            child: state.isLastPage
                ? ElevatedButton.icon(
                    onPressed: cubit.handleStoryCompleteTap,
                    icon: const Icon(Icons.check_circle),
                    label: Text('Complete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.success,
                      foregroundColor: AppColors.lightTextOverlay(),
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: state.canGoNext ? cubit.handleNextPageTap : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('Next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      disabledBackgroundColor: colors.divider,
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Custom page transition builder for page flip animation
  /// Creates a horizontal slide and fade effect
  Widget _buildPageTransition(Widget child, Animation<double> animation) {
    // Slide transition from right to left (like turning a page)
    final slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0), // Start from right
      end: Offset.zero, // End at center
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOut,
    ));

    // Fade transition for smooth appearance
    final fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeIn,
    ));

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }

  /// Custom layout builder to prevent size changes during animation
  /// Ensures smooth transitions by stacking widgets
  Widget _buildPageLayout(Widget? currentChild, List<Widget> previousChildren) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        ...previousChildren,
        if (currentChild != null) currentChild,
      ],
    );
  }

  void _handleEvent(BuildContext context, StoryTaleEvent event) {
    switch (event) {
      case StoryTaleEventError(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage()),
            backgroundColor: ageGroup.colors.error,
          ),
        );

      case StoryTaleEventCompleted():
        // Navigate to story end/share screen
        // For now, just show a snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Story completed! 🎉'),
            backgroundColor: ageGroup.colors.success,
          ),
        );
        // TODO: Navigate to StoryEndShareScreen
        Navigator.pop(context);

      case StoryTaleEventChoiceSelected():
        // Choice was selected, continue to next page automatically
        // No action needed here as cubit handles it
        break;
    }
  }
}