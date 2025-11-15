import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:bloc_presentation/bloc_presentation.dart";
import "package:taletime/core/di/bloc_factory.dart";
import "package:taletime/core/presentation/extensions/app_exception_extensions.dart";
import "package:taletime/core/theme/app_spacing.dart";
import "package:taletime/features/story/presentation/story_cubit.dart";

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<StoryCubit>(
        create: (_) => context.read<BlocFactory>().get<StoryCubit>(),
        child: const _StoryScreen(),
      );
}

class _StoryScreen extends StatelessWidget {
  const _StoryScreen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<StoryCubit, StoryEvent>(
      listener: _handleEvent,
      child: BlocBuilder<StoryCubit, StoryState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state.story == null) {
            return Scaffold(
              appBar: AppBar(title: const Text("Story")),
              body: const Center(
                child: Text("No story loaded"),
              ),
            );
          }

          final story = state.story!;
          if (state.currentPageIndex >= story.pages.length) {
            return Scaffold(
              appBar: AppBar(title: const Text("Story")),
              body: const Center(
                child: Text("Invalid page index"),
              ),
            );
          }

          final currentPage = story.pages[state.currentPageIndex];

          final theme = Theme.of(context);

          return Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: Stack(
              children: [
                // Full screen story image
                _StoryImageView(
                  imageUrl: currentPage.imageUrl,
                  pageNumber: state.currentPageIndex + 1,
                  totalPages: story.pages.length,
                ),

                // Text balloon overlay (only visible when isTextVisible is true)
                if (state.isTextVisible)
                  _TextBalloonOverlay(text: currentPage.text),

                // Top controls bar
                _TopControlsBar(
                  pageNumber: state.currentPageIndex + 1,
                  totalPages: story.pages.length,
                  isTextVisible: state.isTextVisible,
                  onToggleText: () =>
                      context.read<StoryCubit>().handleToggleTextVisibility(),
                  onClose: () => Navigator.of(context).pop(),
                ),

                // Navigation buttons
                _NavigationButtons(
                  canGoBack: state.currentPageIndex > 0,
                  canGoForward: state.currentPageIndex < story.pages.length - 1,
                  onPrevious: () =>
                      context.read<StoryCubit>().handlePreviousPageTap(),
                  onNext: () => context.read<StoryCubit>().handleNextPageTap(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, StoryEvent event) {
    switch (event) {
      case StoryErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
    }
  }
}

/// Full screen image view
class _StoryImageView extends StatelessWidget {
  const _StoryImageView({
    required this.imageUrl,
    required this.pageNumber,
    required this.totalPages,
  });

  final String? imageUrl;
  final int pageNumber;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox.expand(
      child: imageUrl != null
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: theme.colorScheme.primary,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ),
            )
          : Container(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ),
    );
  }
}

/// Text balloon overlay displayed over the image
class _TextBalloonOverlay extends StatelessWidget {
  const _TextBalloonOverlay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 80, // Leave room for navigation buttons
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            height: 1.5,
            fontSize: 18,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Top controls bar with page indicator, eye icon, and close button
class _TopControlsBar extends StatelessWidget {
  const _TopControlsBar({
    required this.pageNumber,
    required this.totalPages,
    required this.isTextVisible,
    required this.onToggleText,
    required this.onClose,
  });

  final int pageNumber;
  final int totalPages;
  final bool isTextVisible;
  final VoidCallback onToggleText;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.surface.withOpacity(0.7),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Close button
              IconButton(
                onPressed: onClose,
                icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
                tooltip: "Close",
              ),

              // Page indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Page $pageNumber of $totalPages",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Eye icon toggle
              IconButton(
                onPressed: onToggleText,
                icon: Icon(
                  isTextVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: theme.colorScheme.onSurface,
                ),
                tooltip: isTextVisible ? "Hide text" : "Show text",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Navigation buttons for previous/next page
class _NavigationButtons extends StatelessWidget {
  const _NavigationButtons({
    required this.canGoBack,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
  });

  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Previous button
              if (canGoBack)
                FloatingActionButton(
                  onPressed: onPrevious,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.arrow_back,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                )
              else
                const SizedBox(width: 56), // Placeholder for alignment

              // Next button
              if (canGoForward)
                FloatingActionButton(
                  onPressed: onNext,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.arrow_forward,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                )
              else
                const SizedBox(width: 56), // Placeholder for alignment
            ],
          ),
        ),
      ),
    );
  }
}
