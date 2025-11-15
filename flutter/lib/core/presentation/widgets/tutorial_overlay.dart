import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/colors/app_colors.dart';
import 'package:taletime/core/theme/app_animations.dart';
import 'package:taletime/core/theme/app_spacing.dart';

/// Tutorial step data model
class TutorialStep {
  const TutorialStep({
    required this.title,
    required this.description,
    required this.targetKey,
    this.icon,
    this.position = TutorialPosition.bottom,
  });

  final String title;
  final String description;
  final GlobalKey targetKey;
  final IconData? icon;
  final TutorialPosition position;
}

/// Position of the tutorial overlay relative to the target
enum TutorialPosition {
  top,
  bottom,
  left,
  right,
  center,
}

/// Tutorial overlay widget that displays contextual help
///
/// Shows an animated overlay with tutorial content pointing to
/// specific UI elements. Supports age-appropriate styling.
class TutorialOverlay extends StatefulWidget {
  const TutorialOverlay({
    required this.steps,
    required this.onComplete,
    required this.ageGroup,
    this.backgroundColor,
    super.key,
  });

  final List<TutorialStep> steps;
  final VoidCallback onComplete;
  final AgeGroup ageGroup;
  final Color? backgroundColor;

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.durationMedium,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: AppAnimations.curveStandard,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: AppAnimations.curveOvershoot,
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < widget.steps.length - 1) {
      setState(() {
        _currentStep++;
        _animationController.reset();
        _animationController.forward();
      });
    } else {
      widget.onComplete();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _animationController.reset();
        _animationController.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentStep];
    final targetContext = step.targetKey.currentContext;

    if (targetContext == null) {
      return const SizedBox.shrink();
    }

    final renderBox = targetContext.findRenderObject() as RenderBox;
    final targetPosition = renderBox.localToGlobal(Offset.zero);
    final targetSize = renderBox.size;

    return Stack(
      children: [
        // Semi-transparent background
        Positioned.fill(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              color: widget.backgroundColor ??
                  Colors.black.withOpacity(
                      widget.ageGroup == AgeGroup.young ? 0.5 : 0.7),
            ),
          ),
        ),

        // Highlight target area
        Positioned(
          left: targetPosition.dx - 8,
          top: targetPosition.dy - 8,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              width: targetSize.width + 16,
              height: targetSize.height + 16,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AgeGroupColors.getColors(widget.ageGroup).primary,
                  width: 3,
                ),
              ),
            ),
          ),
        ),

        // Tutorial content
        Positioned(
          left: 0,
          right: 0,
          top: _calculateContentPosition(
            targetPosition,
            targetSize,
            step.position,
          ),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: _buildTutorialCard(step),
            ),
          ),
        ),
      ],
    );
  }

  double _calculateContentPosition(
    Offset targetPosition,
    Size targetSize,
    TutorialPosition position,
  ) {
    switch (position) {
      case TutorialPosition.top:
        return targetPosition.dy - 200;
      case TutorialPosition.bottom:
        return targetPosition.dy + targetSize.height + 20;
      case TutorialPosition.center:
        return MediaQuery.of(context).size.height / 2 - 100;
      case TutorialPosition.left:
      case TutorialPosition.right:
        return targetPosition.dy;
    }
  }

  Widget _buildTutorialCard(TutorialStep step) {
    final colors = AgeGroupColors.getColors(widget.ageGroup);
    final textSize = _getTextSize();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Card(
        color: colors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              widget.ageGroup == AgeGroup.young ? 20 : 16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon (optional)
              if (step.icon != null) ...[
                Icon(
                  step.icon,
                  size: widget.ageGroup == AgeGroup.young ? 48 : 36,
                  color: colors.primary,
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Title
              Text(
                step.title,
                style: TextStyle(
                  fontSize: textSize.title,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Description
              Text(
                step.description,
                style: TextStyle(
                  fontSize: textSize.body,
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Progress indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.steps.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == _currentStep
                          ? colors.primary
                          : colors.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Navigation buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: _previousStep,
                      child: Text(
                        'Back',
                        style: TextStyle(fontSize: textSize.button),
                      ),
                    )
                  else
                    const SizedBox(width: 80),
                  ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                    ),
                    child: Text(
                      _currentStep == widget.steps.length - 1
                          ? 'Got it!'
                          : 'Next',
                      style: TextStyle(fontSize: textSize.button),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({double title, double body, double button}) _getTextSize() {
    switch (widget.ageGroup) {
      case AgeGroup.young:
        return (title: 24.0, body: 18.0, button: 18.0);
      case AgeGroup.middle:
        return (title: 20.0, body: 16.0, button: 16.0);
      case AgeGroup.older:
        return (title: 18.0, body: 14.0, button: 14.0);
    }
  }
}
