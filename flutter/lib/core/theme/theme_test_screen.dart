import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';

/// Test screen to verify theming system works correctly
class ThemeTestScreen extends StatefulWidget {
  const ThemeTestScreen({super.key});

  @override
  State<ThemeTestScreen> createState() => _ThemeTestScreenState();
}

class _ThemeTestScreenState extends State<ThemeTestScreen> {
  AgeGroup _selectedAgeGroup = AgeGroup.middle;
  bool _isDarkMode = false;
  bool _showCharacterCard = true;
  bool _showStoryCard = true;
  bool _showChoiceButtons = true;

  @override
  Widget build(BuildContext context) {
    // Create theme for selected age group
    final theme = AppTheme.createTheme(
      ageGroup: _selectedAgeGroup,
      isDarkMode: _isDarkMode,
    );

    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: theme.colorScheme.background,
        appBar: AppBar(
          title: const Text('TaleTime Theme Test'),
          actions: [
            IconButton(
              icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                setState(() {
                  _isDarkMode = !_isDarkMode;
                });
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: AppSpacing.screenPadding(_selectedAgeGroup),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Age Group Selector
              _buildAgeGroupSelector(),
              SizedBox(height: AppSpacing.lg),

              // Typography Showcase
              _buildTypographyShowcase(theme),
              SizedBox(height: AppSpacing.lg),

              // Color Palette
              _buildColorPalette(),
              SizedBox(height: AppSpacing.lg),

              // Buttons Showcase
              _buildButtonsShowcase(theme),
              SizedBox(height: AppSpacing.lg),

              // Cards Showcase
              if (_showCharacterCard) ...[
                _buildCharacterCard(),
                SizedBox(height: AppSpacing.lg),
              ],

              if (_showStoryCard) ...[
                _buildStoryCard(),
                SizedBox(height: AppSpacing.lg),
              ],

              // Choice Buttons
              if (_showChoiceButtons) ...[
                _buildChoiceButtons(),
                SizedBox(height: AppSpacing.lg),
              ],

              // Input Field
              _buildInputField(),
              SizedBox(height: AppSpacing.lg),

              // Settings Controls
              _buildSettingsControls(),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Age Group: ${_selectedAgeGroup.label}'),
                action: SnackBarAction(
                  label: 'DISMISS',
                  onPressed: () {},
                ),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildAgeGroupSelector() {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Age Group',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: AgeGroup.values.map((ageGroup) {
                return ChoiceChip(
                  label: Text(ageGroup.label),
                  selected: _selectedAgeGroup == ageGroup,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedAgeGroup = ageGroup;
                      });
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypographyShowcase(ThemeData theme) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Display Large', style: theme.textTheme.displayLarge),
            Text('Display Medium', style: theme.textTheme.displayMedium),
            Text('Display Small', style: theme.textTheme.displaySmall),
            SizedBox(height: AppSpacing.sm),
            Text('Headline Large', style: theme.textTheme.headlineLarge),
            Text('Headline Medium', style: theme.textTheme.headlineMedium),
            Text('Headline Small', style: theme.textTheme.headlineSmall),
            SizedBox(height: AppSpacing.sm),
            Text('Title Large', style: theme.textTheme.titleLarge),
            Text('Title Medium', style: theme.textTheme.titleMedium),
            Text('Title Small', style: theme.textTheme.titleSmall),
            SizedBox(height: AppSpacing.sm),
            Text('Body Large', style: theme.textTheme.bodyLarge),
            Text('Body Medium', style: theme.textTheme.bodyMedium),
            Text('Body Small', style: theme.textTheme.bodySmall),
            SizedBox(height: AppSpacing.sm),
            Text('Story Text', style: AppTextStyles.storyText(_selectedAgeGroup)),
            Text('Character Name', style: AppTextStyles.characterName(_selectedAgeGroup)),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPalette() {
    final colors = _isDarkMode
        ? _selectedAgeGroup.darkColors
        : _selectedAgeGroup.colors;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Palette',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _colorChip('Primary', colors.primary),
                _colorChip('Secondary', colors.secondary),
                _colorChip('Tertiary', colors.tertiary),
                _colorChip('Success', colors.success),
                _colorChip('Warning', colors.warning),
                _colorChip('Error', colors.error),
                _colorChip('Info', colors.info),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildButtonsShowcase(ThemeData theme) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Buttons',
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: AppSpacing.sm),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Elevated Button'),
            ),
            SizedBox(height: AppSpacing.xs),
            FilledButton(
              onPressed: () {},
              child: const Text('Filled Button'),
            ),
            SizedBox(height: AppSpacing.xs),
            OutlinedButton(
              onPressed: () {},
              child: const Text('Outlined Button'),
            ),
            SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: () {},
              child: const Text('Text Button'),
            ),
            SizedBox(height: AppSpacing.xs),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.star),
              label: const Text('Button with Icon'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterCard() {
    return Container(
      height: 150,
      decoration: AppCardThemes.characterCardDecoration(
        _selectedAgeGroup,
        isSelected: true,
        characterType: 'animal',
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pets,
              size: AppSpacing.iconSize(_selectedAgeGroup, type: IconSizeType.xlarge),
              color: AppColors.characterTypeColors['animal'],
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              'Brave Lion',
              style: AppTextStyles.characterName(_selectedAgeGroup),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryCard() {
    return Container(
      height: 120,
      decoration: AppCardThemes.storyCardDecoration(
        _selectedAgeGroup,
        isSelected: false,
      ),
      padding: AppSpacing.cardPadding(_selectedAgeGroup),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'The Magic Forest',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'An adventure awaits in the enchanted woods...',
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceButtons() {
    final choiceTheme = AppWidgetThemes.choiceButtonTheme(_selectedAgeGroup);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Story Choice',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          height: choiceTheme.minHeight,
          decoration: choiceTheme.decoration(false),
          child: InkWell(
            onTap: () {},
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.explore,
                    size: choiceTheme.iconSize,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Explore the cave',
                    style: choiceTheme.textStyle,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Container(
          height: choiceTheme.minHeight,
          decoration: choiceTheme.decoration(true),
          child: InkWell(
            onTap: () {},
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_walk,
                    size: choiceTheme.iconSize,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text(
                    'Continue on the path',
                    style: choiceTheme.textStyle,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField() {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Input Field',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: AppSpacing.sm),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Character Name',
                hintText: 'Enter a name for your character',
                prefixIcon: Icon(Icons.person),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsControls() {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding(_selectedAgeGroup),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              title: const Text('Show Character Card'),
              value: _showCharacterCard,
              onChanged: (value) {
                setState(() {
                  _showCharacterCard = value;
                });
              },
            ),
            CheckboxListTile(
              title: const Text('Show Story Card'),
              value: _showStoryCard,
              onChanged: (value) {
                setState(() {
                  _showStoryCard = value ?? false;
                });
              },
            ),
            RadioListTile<bool>(
              title: const Text('Show Choice Buttons'),
              value: true,
              groupValue: _showChoiceButtons,
              onChanged: (value) {
                setState(() {
                  _showChoiceButtons = value ?? false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}