import 'package:flutter/material.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/domain/entities/story.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';

/// Screen for viewing saved stories with full page navigation
///
/// Displays a saved story with:
/// - Page-by-page navigation (previous/next)
/// - Text visibility toggle
/// - Page indicator showing current page of total
/// - Event choices (if applicable to the page)
class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    required this.story,
    super.key,
  });

  final Story story;

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  late int _currentPageIndex;
  late bool _isTextVisible;

  @override
  void initState() {
    super.initState();
    _currentPageIndex = 0;
    _isTextVisible = true;
  }

  void _goToNextPage() {
    if (_currentPageIndex < widget.story.pages.length - 1) {
      setState(() {
        _currentPageIndex++;
      });
    }
  }

  void _goToPreviousPage() {
    if (_currentPageIndex > 0) {
      setState(() {
        _currentPageIndex--;
      });
    }
  }

  void _toggleTextVisibility() {
    setState(() {
      _isTextVisible = !_isTextVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ageGroup = widget.story.ageGroup;
    final colors = ageGroup.colors;
    final currentPage = widget.story.pages[_currentPageIndex];
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        title: Text(
          widget.story.title,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: colors.onPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isTextVisible ? Icons.visibility_off : Icons.visibility,
              color: colors.onPrimary,
              size: AppSpacing.iconSize(ageGroup),
            ),
            onPressed: _toggleTextVisibility,
            tooltip: _isTextVisible ? 'Hide text' : 'Show text',
          ),
        ],
      ),
      body: Column(
        children: [
          // Page indicator
          _buildPageIndicator(ageGroup, colors),

          // Story content (image + text)
          Expanded(
            child: _buildStoryContent(currentPage, ageGroup, colors),
          ),

          // Navigation buttons
          _buildNavigationButtons(ageGroup, colors),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(AgeGroup ageGroup, AgeGroupColors colors) {
    final theme = Theme.of(context);
    final pageNumber = _currentPageIndex + 1;
    final totalPages = widget.story.pages.length;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.onSurface.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Page $pageNumber of $totalPages',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryContent(
    StoryPage page,
    AgeGroup ageGroup,
    AgeGroupColors colors,
  ) {
    return Stack(
      children: [
        // Story image
        if (page.imageUrl != null)
          Positioned.fill(
            child: Image.network(
              page.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildImagePlaceholder(colors),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return _buildImagePlaceholder(colors);
              },
            ),
          )
        else
          Positioned.fill(
            child: _buildImagePlaceholder(colors),
          ),

        // Text overlay (if visible)
        if (_isTextVisible) _buildTextOverlay(page, ageGroup, colors),
      ],
    );
  }

  Widget _buildImagePlaceholder(AgeGroupColors colors) {
    return Container(
      color: colors.surface,
      child: Center(
        child: Icon(
          Icons.image_not_supported,
          size: 64,
          color: colors.onSurface.withOpacity(0.3),
        ),
      ),
    );
  }

  Widget _buildTextOverlay(
    StoryPage page,
    AgeGroup ageGroup,
    AgeGroupColors colors,
  ) {
    final theme = Theme.of(context);
    // Use dark overlay colors for better text readability over images
    final overlayColor = colors.background.computeLuminance() > 0.5
        ? AppColors.black
        : colors.surface;
    final textColor = colors.background.computeLuminance() > 0.5
        ? AppColors.lightTextOverlay()
        : colors.onSurface;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: AppSpacing.cardPadding(ageGroup),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              overlayColor.withOpacity(0.7),
              overlayColor.withOpacity(0.9),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Story text
            Text(
              page.text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: textColor,
                height: 1.5,
                shadows: [
                  Shadow(
                    color: overlayColor.withOpacity(0.5),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              textAlign: TextAlign.left,
            ),

            // Event choices (if applicable)
            if (page.hasEvent) ...[
              SizedBox(height: AppSpacing.md),
              _buildEventChoices(page, ageGroup, colors, textColor),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventChoices(
    StoryPage page,
    AgeGroup ageGroup,
    AgeGroupColors colors,
    Color textColor,
  ) {
    final event = page.event!;
    final theme = Theme.of(context);
    final selectedChoiceIndex = event.selectedChoice ?? 0;

    return Container(
      padding: AppSpacing.cardPadding(ageGroup),
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(
          AppSpacing.borderRadius(ageGroup),
        ),
        border: Border.all(
          color: colors.primary.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your choice:',
            style: theme.textTheme.titleSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: colors.shadow.withOpacity(0.3),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            event.choices[selectedChoiceIndex].text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: textColor,
              shadows: [
                Shadow(
                  color: colors.shadow.withOpacity(0.3),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(AgeGroup ageGroup, AgeGroupColors colors) {
    final canGoBack = _currentPageIndex > 0;
    final canGoNext = _currentPageIndex < widget.story.pages.length - 1;

    // Button padding based on age group
    final buttonPadding = ageGroup == AgeGroup.young
        ? AppSpacing.md
        : ageGroup == AgeGroup.middle
            ? AppSpacing.sm
            : AppSpacing.xs;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.onSurface.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Previous button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: canGoBack ? _goToPreviousPage : null,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
              style: ElevatedButton.styleFrom(
                backgroundColor: canGoBack ? colors.secondary : colors.onSurface.withOpacity(0.3),
                foregroundColor: colors.onSecondary,
                padding: EdgeInsets.symmetric(
                  vertical: buttonPadding,
                  horizontal: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.borderRadius(ageGroup),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),

          // Next button
          Expanded(
            child: ElevatedButton.icon(
              onPressed: canGoNext ? _goToNextPage : null,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Next'),
              style: ElevatedButton.styleFrom(
                backgroundColor: canGoNext ? colors.primary : colors.onSurface.withOpacity(0.3),
                foregroundColor: colors.onPrimary,
                padding: EdgeInsets.symmetric(
                  vertical: buttonPadding,
                  horizontal: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.borderRadius(ageGroup),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
