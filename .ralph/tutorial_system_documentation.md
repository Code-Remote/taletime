# Tutorial System Documentation

## Overview

The tutorial system provides contextual help and visual instructions for first-time users in TaleTime. It includes:

1. **Tutorial Service**: Manages tutorial state (which tutorials have been shown)
2. **Tutorial Overlay**: Animated overlay that highlights UI elements with instructions
3. **Help Button**: On-demand tutorial trigger for any screen
4. **Tutorial Manager**: Automatically shows tutorials on first screen visit
5. **Tutorial Content**: Pre-defined age-appropriate tutorial steps for each screen

## Architecture

```
core/
├── services/
│   └── tutorial_service.dart          # Tutorial state management
└── presentation/
    └── widgets/
        ├── tutorial_overlay.dart       # Overlay widget with animations
        ├── help_button.dart            # Help button & TutorialManager
        └── tutorial_content.dart       # Pre-defined tutorial content
```

## How to Add Tutorials to a Screen

### Step 1: Import Required Dependencies

```dart
import 'package:taletime/core/presentation/widgets/help_button.dart';
import 'package:taletime/core/presentation/widgets/tutorial_content.dart';
import 'package:taletime/core/utils/age_helper.dart';
```

### Step 2: Convert Screen to StatefulWidget (if needed)

Tutorials require GlobalKeys for targeting UI elements, which need to persist across builds.

```dart
class MyScreen extends StatefulWidget {
  const MyScreen({super.key});

  @override
  State<MyScreen> createState() => _MyScreenState();
}
```

### Step 3: Add GlobalKeys and Age Group State

```dart
class _MyScreenState extends State<MyScreen> {
  // GlobalKeys for tutorial targets
  final GlobalKey _importantButtonKey = GlobalKey();
  final GlobalKey _anotherElementKey = GlobalKey();

  // Age group for tutorial content
  AgeGroup _ageGroup = AgeGroup.middle;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgeGroup();
  }

  Future<void> _loadAgeGroup() async {
    final ageGroup = await AgeHelper.getCurrentAgeGroup();
    setState(() {
      _ageGroup = ageGroup;
      _isLoading = false;
    });
  }

  // ... rest of implementation
}
```

### Step 4: Add Tutorial Content to tutorial_content.dart

Add a screen ID constant and tutorial step generator:

```dart
// In TutorialScreens class
class TutorialScreens {
  // ... existing screens
  static const String myNewScreen = 'my_new_screen';
}

// In TutorialContent class
class TutorialContent {
  // ... existing tutorials

  static List<TutorialStep> getMyNewScreenTutorial(
    AgeGroup ageGroup,
    GlobalKey buttonKey,
    GlobalKey elementKey,
  ) {
    final isYoung = ageGroup == AgeGroup.young;

    return [
      TutorialStep(
        title: isYoung ? 'Welcome!' : 'Welcome to My Screen',
        description: isYoung
            ? 'This is where you do cool things!'
            : 'Learn how to use this screen effectively.',
        targetKey: buttonKey,
        icon: Icons.info_outline,
        position: TutorialPosition.center,
      ),
      TutorialStep(
        title: isYoung ? 'Tap Here' : 'Use This Button',
        description: isYoung
            ? 'Press this to make something happen!'
            : 'Click this button to perform the action.',
        targetKey: buttonKey,
        icon: Icons.touch_app,
      ),
      // Add more steps as needed
    ];
  }
}
```

### Step 5: Wrap Screen with TutorialManager

```dart
@override
Widget build(BuildContext context) {
  if (_isLoading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  return TutorialManager(
    screenId: TutorialScreens.myNewScreen,
    ageGroup: _ageGroup,
    tutorialSteps: TutorialContent.getMyNewScreenTutorial(
      _ageGroup,
      _importantButtonKey,
      _anotherElementKey,
    ),
    child: Scaffold(
      // ... your screen content
    ),
  );
}
```

### Step 6: Add HelpButton (Optional but Recommended)

Add a help button to allow users to replay the tutorial:

```dart
Scaffold(
  appBar: AppBar(
    title: Text('My Screen'),
    actions: [
      HelpButton(
        screenId: TutorialScreens.myNewScreen,
        ageGroup: _ageGroup,
        tutorialSteps: TutorialContent.getMyNewScreenTutorial(
          _ageGroup,
          _importantButtonKey,
          _anotherElementKey,
        ),
      ),
    ],
  ),
  body: // ... content
)
```

### Step 7: Assign GlobalKeys to Target Widgets

```dart
ElevatedButton(
  key: _importantButtonKey,  // <-- Add the key here
  onPressed: () {},
  child: Text('Important Button'),
),
```

## Tutorial Overlay Positions

The tutorial overlay can be positioned relative to the target:

- `TutorialPosition.top` - Above the target
- `TutorialPosition.bottom` - Below the target
- `TutorialPosition.left` - Left of the target
- `TutorialPosition.right` - Right of the target
- `TutorialPosition.center` - Centered on screen

## Age-Appropriate Content Guidelines

When creating tutorial content:

### For Ages 3-5 (Young):
- Very simple language
- Short titles (1-3 words)
- Simple descriptions (5-10 words)
- Large, friendly icons
- Bright, enthusiastic tone

Example:
```dart
title: 'Tap Here!'
description: 'Press this to make magic!'
```

### For Ages 6-8 (Middle):
- Clear, simple language
- Moderate length titles/descriptions
- Encouraging tone
- Action-oriented

Example:
```dart
title: 'Create Story'
description: 'Tap this button to start making your own story!'
```

### For Ages 9-12 (Older):
- More sophisticated language
- Detailed explanations
- Professional but friendly tone
- Feature-focused

Example:
```dart
title: 'Story Creation'
description: 'Click here to begin creating a personalized story adventure.'
```

## TutorialService API

### Check if tutorial has been shown

```dart
final service = TutorialService();
final result = await service.hasTutorialBeenShown('screen_id');
if (result.isSuccess && result.data == false) {
  // Show tutorial
}
```

### Mark tutorial as shown

```dart
await service.markTutorialAsShown('screen_id');
```

### Reset a specific tutorial

```dart
await service.resetTutorial('screen_id');
```

### Reset all tutorials (for Settings)

```dart
await service.resetAllTutorials();
```

### Enable/disable tutorials globally

```dart
// Disable
await service.setTutorialsEnabled(false);

// Enable
await service.setTutorialsEnabled(true);

// Check status
final result = await service.areTutorialsEnabled();
```

### Check if tutorial should be shown (considers both global setting and per-screen state)

```dart
final result = await service.shouldShowTutorial('screen_id');
if (result.isSuccess && result.data) {
  // Show tutorial
}
```

## Settings Integration

Add tutorial management options to the Settings screen:

```dart
// Reset all tutorials button
ElevatedButton(
  onPressed: () async {
    final service = TutorialService();
    await service.resetAllTutorials();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('All tutorials reset!')),
    );
  },
  child: Text('Reset All Tutorials'),
),

// Enable/disable tutorials toggle
SwitchListTile(
  title: Text('Show Help Tutorials'),
  subtitle: Text('Enable tutorial overlays for first-time screen visits'),
  value: _tutorialsEnabled,
  onChanged: (value) async {
    final service = TutorialService();
    await service.setTutorialsEnabled(value);
    setState(() {
      _tutorialsEnabled = value;
    });
  },
),
```

## Best Practices

1. **Always provide age-appropriate content**: Use different text for each age group
2. **Keep tutorials short**: 2-4 steps maximum per screen
3. **Target important elements first**: Start with the most critical UI elements
4. **Use clear icons**: Choose intuitive icons that match the tutorial content
5. **Test with target age groups**: Verify tutorials are understandable
6. **Always include a HelpButton**: Allow users to replay tutorials
7. **Don't show tutorials on every visit**: Use TutorialManager to show only once
8. **Handle loading states**: Show loading indicator while fetching age group

## Example Implementation

See `MainMenuScreen` for a complete implementation example:
- `/Users/evertkpn/Documents/crprojects/ralph/my-ralphy-proj/flutter/lib/features/home/presentation/main_menu_screen.dart`

## Testing

### Manual Testing
1. Clear app data to reset tutorial state
2. Navigate to screen
3. Verify tutorial shows automatically
4. Complete tutorial
5. Navigate away and return - tutorial should not show again
6. Tap help button - tutorial should show on demand

### Unit Testing
Create tests for TutorialService methods:

```dart
test('should mark tutorial as shown', () async {
  final service = TutorialService();

  // Initially not shown
  var result = await service.hasTutorialBeenShown('test_screen');
  expect(result.data, false);

  // Mark as shown
  await service.markTutorialAsShown('test_screen');

  // Should now be shown
  result = await service.hasTutorialBeenShown('test_screen');
  expect(result.data, true);
});
```

## Troubleshooting

### Tutorial doesn't show

**Problem**: Tutorial overlay doesn't appear on first screen visit

**Solutions**:
1. Check that `TutorialManager` is wrapping the screen
2. Verify `screenId` matches between `TutorialManager` and tutorial content
3. Ensure GlobalKeys are assigned to target widgets
4. Check if tutorials are globally enabled: `service.areTutorialsEnabled()`
5. Verify tutorial hasn't been marked as shown already

### Target widget not highlighted

**Problem**: Tutorial shows but doesn't highlight the correct widget

**Solutions**:
1. Ensure GlobalKey is assigned to the widget: `MyWidget(key: _myKey)`
2. Wait for widget to render before showing tutorial (handled by TutorialManager)
3. Check that the key passed to TutorialStep matches the widget's key

### Tutorial position is wrong

**Problem**: Tutorial content appears in wrong location

**Solutions**:
1. Adjust `TutorialPosition` parameter in TutorialStep
2. Use `TutorialPosition.center` for full-screen overlays
3. Ensure target widget has rendered before showing tutorial

### Age group not loading

**Problem**: Age group defaults to middle instead of user's selection

**Solutions**:
1. Verify user has selected an age in SelectAgeScreen
2. Check that `AgeHelper.getCurrentAgeGroup()` is being called
3. Ensure UserRepository is properly initialized in DI
4. Check SharedPreferences for stored age group

## Future Enhancements

Potential improvements for the tutorial system:

1. **Animated tutorial mascot**: Character that guides users through tutorials
2. **Voice narration**: Audio instructions for younger children
3. **Interactive tutorials**: Require users to perform actions to proceed
4. **Tutorial progress tracking**: Analytics on which tutorials are completed
5. **A/B testing**: Test different tutorial content for effectiveness
6. **Tutorial hints**: Subtle tooltips instead of full overlays
7. **Contextual help**: Show tutorials based on user behavior patterns

## Conclusion

The tutorial system provides a flexible, age-appropriate way to onboard users to TaleTime. Follow the guidelines above to add helpful tutorials to any screen in the app.
