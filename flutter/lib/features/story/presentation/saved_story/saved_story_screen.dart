import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/presentation/saved_story/saved_story_cubit.dart';
import 'package:taletime/routing/app_routes.dart';

class SavedStoryScreen extends StatelessWidget {
  const SavedStoryScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SavedStoryCubit>(
        create: (_) => context.read<BlocFactory>().get<SavedStoryCubit>(),
        child: const _SavedStoryScreen(),
      );
}

class _SavedStoryScreen extends StatelessWidget {
  const _SavedStoryScreen();

  @override
  Widget build(BuildContext context) {
    // Use middle age group as default for UI spacing/sizing
    // The actual theme colors are already set at app level
    const ageGroup = AgeGroup.middle;
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return BlocPresentationListener<SavedStoryCubit, SavedStoryEvent>(
      listener: _handleEvent,
      child: BlocBuilder<SavedStoryCubit, SavedStoryState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'My Stories',
                style: theme.textTheme.headlineMedium,
              ),
              actions: [
                if (state.hasStories && !state.isLoading)
                  IconButton(
                    onPressed: context.read<SavedStoryCubit>().handleToggleDeleteMode,
                    icon: Icon(
                      state.isDeleteMode ? Icons.close : Icons.delete_outline,
                      size: AppSpacing.iconSize(ageGroup),
                    ),
                    tooltip: state.isDeleteMode ? 'Cancel' : 'Delete Mode',
                  ),
              ],
            ),
            body: state.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: colors.primary,
                      strokeWidth: 4,
                    ),
                  )
                : state.hasStories
                    ? _buildStoryGrid(context, state, ageGroup)
                    : _buildEmptyState(context, ageGroup),
            floatingActionButton: state.isDeleteMode && state.hasSelectedStories
                ? FloatingActionButton.extended(
                    onPressed: () => _showDeleteConfirmation(context, state.selectedCount),
                    backgroundColor: colors.error,
                    icon: const Icon(Icons.delete),
                    label: Text('Delete ${state.selectedCount}'),
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget _buildStoryGrid(BuildContext context, SavedStoryState state, AgeGroup ageGroup) {
    final spacing = AppSpacing.gridSpacing(ageGroup);
    final padding = AppSpacing.screenPadding(ageGroup);
    final crossAxisCount = ageGroup == AgeGroup.young ? 2 : 3;

    return RefreshIndicator(
      onRefresh: context.read<SavedStoryCubit>().handleRefresh,
      child: GridView.builder(
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
          childAspectRatio: 0.75,
        ),
        itemCount: state.stories.length,
        itemBuilder: (context, index) {
          final story = state.stories[index];
          final isSelected = state.selectedStoryIds.contains(story.id);

          return _StoryCard(
            story: story,
            ageGroup: ageGroup,
            isDeleteMode: state.isDeleteMode,
            isSelected: isSelected,
            onTap: () => context.read<SavedStoryCubit>().handleStoryTap(story),
            onLongPress: () => _showStoryOptions(context, story),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AgeGroup ageGroup) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;
    final iconSize = AppSpacing.iconSize(ageGroup, type: IconSizeType.xlarge);

    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding(ageGroup),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: iconSize * 2,
              color: colors.onSurface.withOpacity(0.3),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              'No Stories Yet',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onSurface.withOpacity(0.6),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Create your first adventure!',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showStoryOptions(BuildContext context, Story story) {
    final cubit = context.read<SavedStoryCubit>();
    final theme = Theme.of(context);
    const ageGroup = AgeGroup.middle;
    final colors = ageGroup.colors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.borderRadius(ageGroup, size: RadiusSize.large)),
        ),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.onSurface.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Icon(Icons.visibility, color: colors.primary),
              title: Text('View Story', style: theme.textTheme.bodyLarge),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                cubit.handleStoryTap(story);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: colors.error),
              title: Text(
                'Delete Story',
                style: theme.textTheme.bodyLarge?.copyWith(color: colors.error),
              ),
              onTap: () {
                Navigator.pop(bottomSheetContext);
                _showDeleteConfirmationForSingle(context, story);
              },
            ),
            SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationForSingle(BuildContext context, Story story) {
    final cubit = context.read<SavedStoryCubit>();
    final theme = Theme.of(context);
    const ageGroup = AgeGroup.middle;
    final colors = ageGroup.colors;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppSpacing.borderRadius(ageGroup, size: RadiusSize.large),
          ),
        ),
        title: Text(
          'Delete Story?',
          style: theme.textTheme.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        content: Text(
          'Are you sure you want to delete "${story.title}"?',
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: colors.onSurface)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.handleDeleteSingleStory(story.id);
            },
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int count) {
    final cubit = context.read<SavedStoryCubit>();
    final theme = Theme.of(context);
    const ageGroup = AgeGroup.middle;
    final colors = ageGroup.colors;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppSpacing.borderRadius(ageGroup, size: RadiusSize.large),
          ),
        ),
        title: Text(
          'Delete Stories?',
          style: theme.textTheme.headlineSmall?.copyWith(color: colors.onSurface),
        ),
        content: Text(
          'Are you sure you want to delete $count ${count == 1 ? 'story' : 'stories'}?',
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: colors.onSurface)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.handleDeleteSelectedStories();
            },
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleEvent(BuildContext context, SavedStoryEvent event) {
    const ageGroup = AgeGroup.middle;
    final colors = ageGroup.colors;

    switch (event) {
      case SavedStoryEventError(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exception.getErrorMessage(ageGroup: ageGroup)),
            backgroundColor: colors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSpacing.borderRadius(ageGroup, size: RadiusSize.small),
              ),
            ),
          ),
        );
      case SavedStoryEventNavigateToViewer(:final story):
        // Navigate to story viewer screen
        context.pushNamed(
          AppRoutes.storyViewer,
          extra: story,
        );
      case SavedStoryEventDeletedSuccessfully(:final count):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted $count ${count == 1 ? 'story' : 'stories'}'),
            backgroundColor: colors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppSpacing.borderRadius(ageGroup, size: RadiusSize.small),
              ),
            ),
          ),
        );
    }
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.ageGroup,
    required this.isDeleteMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final Story story;
  final AgeGroup ageGroup;
  final bool isDeleteMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;
    final borderRadius = AppSpacing.borderRadius(ageGroup, size: RadiusSize.medium);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        elevation: isSelected ? 8 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: isSelected
              ? BorderSide(color: colors.primary, width: 3)
              : BorderSide.none,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Story cover image
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(borderRadius),
                    ),
                    child: _buildCoverImage(colors),
                  ),
                ),
                // Story info
                Padding(
                  padding: AppSpacing.cardPadding(ageGroup),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        story.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        _formatDate(story.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Selection checkbox (only in delete mode)
            if (isDeleteMode)
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (_) => onTap(),
                    shape: const CircleBorder(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverImage(AgeGroupColors colors) {
    final coverImageUrl = story.pages.isNotEmpty ? story.pages[0].imageUrl : null;

    if (coverImageUrl != null && coverImageUrl.isNotEmpty) {
      return Image.network(
        coverImageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(colors),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildPlaceholder(colors);
        },
      );
    }

    return _buildPlaceholder(colors);
  }

  Widget _buildPlaceholder(AgeGroupColors colors) {
    return Container(
      color: colors.primary.withOpacity(0.1),
      child: Center(
        child: Icon(
          Icons.auto_stories,
          size: 48,
          color: colors.primary.withOpacity(0.3),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM d, y').format(date);
    }
  }
}