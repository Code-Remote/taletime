import 'package:flutter/material.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_text_styles.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';

/// Widget that displays a regular story page with image and text
///
/// This is a dumb widget that receives everything through constructor.
/// Follows WIDGET_RULES.md guidelines.
class StoryPageWidget extends StatelessWidget {
  const StoryPageWidget({
    super.key,
    required this.page,
    required this.ageGroup,
    required this.isTextVisible,
  });

  final StoryPage page;
  final AgeGroup ageGroup;
  final bool isTextVisible;

  @override
  Widget build(BuildContext context) {
    final colors = ageGroup.colors;

    return Stack(
      children: [
        // Story image (full screen)
        _buildStoryImage(colors),

        // Text balloon overlay (if visible)
        if (isTextVisible)
          _buildTextBalloon(colors),
      ],
    );
  }

  Widget _buildStoryImage(AgeGroupColors colors) {
    // For MVP, if no image URL, show a placeholder
    if (page.imageUrl == null || page.imageUrl!.isEmpty) {
      return Container(
        color: colors.cardBackground,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_outlined,
                size: 100,
                color: colors.divider,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                'Image loading...',
                style: AppTextStyles.createTextTheme(ageGroup).bodyMedium?.copyWith(
                  color: colors.onBackground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Display the actual story image
    return Image.network(
      page.imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          color: colors.cardBackground,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
              color: colors.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: colors.cardBackground,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image,
                  size: 100,
                  color: colors.error,
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  'Could not load image',
                  style: AppTextStyles.createTextTheme(ageGroup).bodyMedium?.copyWith(
                    color: colors.onBackground,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextBalloon(AgeGroupColors colors) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedOpacity(
        opacity: isTextVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: EdgeInsets.all(AppSpacing.md),
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surface.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.primary,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            page.text,
            style: AppTextStyles.storyText(ageGroup).copyWith(
              color: colors.onSurface,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ),
    );
  }
}
