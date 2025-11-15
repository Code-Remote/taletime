import 'package:flutter/material.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_text_styles.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/features/story/domain/entities/story_page.dart';

/// Widget that displays an event page with choices
///
/// This is a dumb widget that receives everything through constructor.
/// Follows WIDGET_RULES.md guidelines.
class StoryEventWidget extends StatelessWidget {
  const StoryEventWidget({
    super.key,
    required this.page,
    required this.ageGroup,
    required this.onChoiceSelected,
  });

  final StoryPage page;
  final AgeGroup ageGroup;
  final void Function(int choiceIndex) onChoiceSelected;

  @override
  Widget build(BuildContext context) {
    final colors = ageGroup.colors;
    final event = page.event;

    if (event == null) {
      // Shouldn't happen, but handle gracefully
      return Center(
        child: Text(
          'No event found',
          style: AppTextStyles.createTextTheme(ageGroup).bodyLarge?.copyWith(
            color: colors.error,
          ),
        ),
      );
    }

    return Container(
      color: colors.background,
      child: Column(
        children: [
          // Event image (if available)
          if (page.imageUrl != null && page.imageUrl!.isNotEmpty)
            Expanded(
              flex: 2,
              child: _buildEventImage(colors),
            ),

          // Event description and choices
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Event description
                  _buildEventDescription(colors, event.description),

                  SizedBox(height: AppSpacing.xl),

                  // "What should [character] do?" text
                  Text(
                    'What should you do?',
                    style: AppTextStyles.createTextTheme(ageGroup).headlineSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: AppSpacing.lg),

                  // Choice buttons
                  ...List.generate(
                    event.choices.length,
                    (index) => Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildChoiceButton(
                        colors,
                        event.choices[index].text,
                        event.choices[index].icon,
                        index,
                        isSelected: event.selectedChoice == index,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventImage(AgeGroupColors colors) {
    if (page.imageUrl == null || page.imageUrl!.isEmpty) {
      return Container(
        color: colors.cardBackground,
        child: Center(
          child: Icon(
            Icons.help_outline,
            size: 80,
            color: colors.primary,
          ),
        ),
      );
    }

    return Image.network(
      page.imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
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
            child: Icon(
              Icons.broken_image,
              size: 80,
              color: colors.error,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEventDescription(AgeGroupColors colors, String description) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.primary.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Text(
        description,
        style: AppTextStyles.storyText(ageGroup).copyWith(
          color: colors.onSurface,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildChoiceButton(
    AgeGroupColors colors,
    String text,
    String icon,
    int index, {
    bool isSelected = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChoiceSelected(index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : colors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.primary,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Choice icon
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isSelected ? colors.onPrimary : colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  icon,
                  style: TextStyle(
                    fontSize: 32,
                  ),
                ),
              ),

              SizedBox(width: AppSpacing.md),

              // Choice text
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.choiceText(ageGroup).copyWith(
                    color: isSelected ? colors.onPrimary : colors.onBackground,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),

              // Selection indicator
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: colors.onPrimary,
                  size: 32,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
