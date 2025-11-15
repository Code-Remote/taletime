import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/colors/app_colors.dart';
import 'package:taletime/core/presentation/widgets/tutorial_overlay.dart';
import 'package:taletime/core/services/tutorial_service.dart';

/// Help button widget that triggers tutorial overlay
///
/// Can be added to any screen to provide on-demand help.
/// Displays with age-appropriate styling.
class HelpButton extends StatelessWidget {
  const HelpButton({
    required this.screenId,
    required this.tutorialSteps,
    required this.ageGroup,
    this.onTutorialComplete,
    super.key,
  });

  final String screenId;
  final List<TutorialStep> tutorialSteps;
  final AgeGroup ageGroup;
  final VoidCallback? onTutorialComplete;

  @override
  Widget build(BuildContext context) {
    final colors = AgeGroupColors.getColors(ageGroup);

    return IconButton(
      icon: Icon(
        Icons.help_outline,
        color: colors.primary,
        size: ageGroup == AgeGroup.young ? 32 : 24,
      ),
      onPressed: () => _showTutorial(context),
      tooltip: 'Show help',
    );
  }

  void _showTutorial(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TutorialOverlay(
        steps: tutorialSteps,
        ageGroup: ageGroup,
        onComplete: () {
          Navigator.of(context).pop();
          onTutorialComplete?.call();
        },
      ),
    );
  }
}

/// Tutorial manager widget that automatically shows tutorials on first visit
///
/// Wrap a screen with this widget to enable automatic tutorial display
/// on the first time the user visits the screen.
class TutorialManager extends StatefulWidget {
  const TutorialManager({
    required this.screenId,
    required this.tutorialSteps,
    required this.ageGroup,
    required this.child,
    this.onTutorialComplete,
    super.key,
  });

  final String screenId;
  final List<TutorialStep> tutorialSteps;
  final AgeGroup ageGroup;
  final Widget child;
  final VoidCallback? onTutorialComplete;

  @override
  State<TutorialManager> createState() => _TutorialManagerState();
}

class _TutorialManagerState extends State<TutorialManager> {
  final TutorialService _tutorialService = TutorialService();
  bool _isLoading = true;
  bool _showTutorial = false;

  @override
  void initState() {
    super.initState();
    _checkTutorialStatus();
  }

  Future<void> _checkTutorialStatus() async {
    final result = await _tutorialService.shouldShowTutorial(widget.screenId);

    if (result.isSuccess && result.data) {
      setState(() {
        _showTutorial = true;
        _isLoading = false;
      });

      // Show tutorial after a small delay to allow widgets to render
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _showTutorial) {
          _displayTutorial();
        }
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _displayTutorial() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => TutorialOverlay(
        steps: widget.tutorialSteps,
        ageGroup: widget.ageGroup,
        onComplete: () {
          _tutorialService.markTutorialAsShown(widget.screenId);
          Navigator.of(context).pop();
          widget.onTutorialComplete?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
