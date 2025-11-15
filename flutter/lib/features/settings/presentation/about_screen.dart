import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/presentation/utils/age_helper.dart';
import 'package:taletime/core/theme/app_colors.dart';
import 'package:taletime/core/theme/app_spacing.dart';
import 'package:taletime/core/widgets/tutorial/tutorial_manager.dart';
import 'package:taletime/core/widgets/tutorial/tutorial_content.dart';

/// About screen with app information, help, and tutorial access
///
/// WIDGET_RULES COMPLIANCE:
/// - No async operations in widget
/// - No direct service access
/// - Uses age-appropriate theming
/// - All navigation through context methods
/// - Under 300 lines
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String appVersion = '1.0.0';
  static const String appName = 'TaleTime';
  static const String appDescription = 'Create magical stories with your own characters!';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ageGroup = AgeHelper.getAgeGroup(context);
    final colors = ageGroup.colors;

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('About & Help'),
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AppInfoCard(ageGroup: ageGroup),
              SizedBox(height: AppSpacing.lg),
              _HelpSection(ageGroup: ageGroup),
              SizedBox(height: AppSpacing.lg),
              _TutorialSection(ageGroup: ageGroup),
              SizedBox(height: AppSpacing.lg),
              _CreditsSection(ageGroup: ageGroup),
            ],
          ),
        ),
      ),
    );
  }
}

/// App information card with logo, name, and version
class _AppInfoCard extends StatelessWidget {
  const _AppInfoCard({required this.ageGroup});

  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            // App Icon/Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: colors.primary.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.auto_stories,
                size: 60,
                color: colors.primary,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            // App Name
            Text(
              AboutScreen.appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            // Version
            Text(
              'Version ${AboutScreen.appVersion}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            // Description
            Text(
              AboutScreen.appDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Help section with usage tips and getting started info
class _HelpSection extends StatelessWidget {
  const _HelpSection({required this.ageGroup});

  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    final helpContent = _getAgeAppropriateHelpContent(ageGroup);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, color: colors.primary, size: 28),
                SizedBox(width: AppSpacing.sm),
                Text(
                  'How to Use TaleTime',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            ...helpContent.map((item) => _HelpItem(
              icon: item['icon'] as IconData,
              title: item['title'] as String,
              description: item['description'] as String,
              colors: colors,
            )),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getAgeAppropriateHelpContent(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return [
          {
            'icon': Icons.face,
            'title': 'Pick Your Hero',
            'description': 'Choose or create a fun character!',
          },
          {
            'icon': Icons.landscape,
            'title': 'Choose a Place',
            'description': 'Where will your story happen?',
          },
          {
            'icon': Icons.auto_stories,
            'title': 'Make Choices',
            'description': 'Tap to decide what happens next!',
          },
          {
            'icon': Icons.save,
            'title': 'Keep Your Story',
            'description': 'Save it to read again later!',
          },
        ];
      case AgeGroup.middle:
        return [
          {
            'icon': Icons.person_add,
            'title': 'Create Your Character',
            'description': 'Design a unique hero with special traits!',
          },
          {
            'icon': Icons.explore,
            'title': 'Select Your Setting',
            'description': 'Pick from forests, castles, space, and more!',
          },
          {
            'icon': Icons.create,
            'title': 'Shape Your Story',
            'description': 'Make choices that change the adventure!',
          },
          {
            'icon': Icons.book,
            'title': 'Save & Share',
            'description': 'Keep your stories in your personal library!',
          },
        ];
      case AgeGroup.older:
        return [
          {
            'icon': Icons.psychology,
            'title': 'Character Creation',
            'description': 'Build a detailed character with personality traits and abilities.',
          },
          {
            'icon': Icons.public,
            'title': 'World Building',
            'description': 'Choose settings that influence your story\'s themes and events.',
          },
          {
            'icon': Icons.directions_alt,
            'title': 'Interactive Storytelling',
            'description': 'Make decisions that create unique branching narratives.',
          },
          {
            'icon': Icons.collections_bookmark,
            'title': 'Story Management',
            'description': 'Organize, review, and share your story collection.',
          },
        ];
    }
  }
}

/// Individual help item with icon and description
class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String description;
  final AgeGroupColors colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: colors.primary, size: 24),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tutorial section with buttons to launch tutorials
class _TutorialSection extends StatelessWidget {
  const _TutorialSection({required this.ageGroup});

  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.school, color: colors.primary, size: 28),
                SizedBox(width: AppSpacing.sm),
                Text(
                  'Tutorials',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              _getTutorialDescription(ageGroup),
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: AppSpacing.md),
            _TutorialButton(
              label: 'Show Main Menu Tutorial',
              icon: Icons.home,
              screenId: TutorialContent.mainMenuScreen,
              colors: colors,
            ),
            SizedBox(height: AppSpacing.sm),
            _TutorialButton(
              label: 'Show Character Creation Tutorial',
              icon: Icons.person_add,
              screenId: TutorialContent.characterSetupScreen,
              colors: colors,
            ),
          ],
        ),
      ),
    );
  }

  String _getTutorialDescription(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'Want to see the help again? Tap a button below!';
      case AgeGroup.middle:
        return 'Need a refresher? Replay tutorials to learn how to use TaleTime!';
      case AgeGroup.older:
        return 'Access interactive tutorials to master all features of TaleTime.';
    }
  }
}

/// Button to launch a specific tutorial
class _TutorialButton extends StatelessWidget {
  const _TutorialButton({
    required this.label,
    required this.icon,
    required this.screenId,
    required this.colors,
  });

  final String label;
  final IconData icon;
  final String screenId;
  final AgeGroupColors colors;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => TutorialManager.showTutorial(context, screenId),
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

/// Credits section with acknowledgments
class _CreditsSection extends StatelessWidget {
  const _CreditsSection({required this.ageGroup});

  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: colors.primary, size: 28),
                SizedBox(width: AppSpacing.sm),
                Text(
                  'About TaleTime',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              _getCreditsText(ageGroup),
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: AppSpacing.md),
            _CreditItem(
              label: 'AI-Powered Stories',
              value: 'Firebase AI',
              theme: theme,
            ),
            _CreditItem(
              label: 'Image Generation',
              value: 'Imagen 3.0',
              theme: theme,
            ),
            _CreditItem(
              label: 'Built With',
              value: 'Flutter',
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  String _getCreditsText(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'TaleTime uses special computer magic to create your stories and pictures!';
      case AgeGroup.middle:
        return 'TaleTime uses AI technology to generate unique stories and images just for you!';
      case AgeGroup.older:
        return 'TaleTime leverages advanced AI technology to create personalized, interactive narratives with custom-generated imagery.';
    }
  }
}

/// Individual credit item
class _CreditItem extends StatelessWidget {
  const _CreditItem({
    required this.label,
    required this.value,
    required this.theme,
  });

  final String label;
  final String value;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
