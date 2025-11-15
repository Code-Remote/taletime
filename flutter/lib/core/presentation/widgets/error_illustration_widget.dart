import 'package:flutter/material.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Error illustration widget with age-appropriate animations
///
/// Displays animated error illustrations that vary by age group:
/// - Ages 3-5: Simple, friendly emoji-based animations
/// - Ages 6-8: Colorful bouncing icons
/// - Ages 9-12: Subtle, professional icons
class ErrorIllustrationWidget extends StatefulWidget {
  final String emoji;
  final AgeGroup ageGroup;
  final double size;

  const ErrorIllustrationWidget({
    super.key,
    required this.emoji,
    required this.ageGroup,
    this.size = 80.0,
  });

  @override
  State<ErrorIllustrationWidget> createState() => _ErrorIllustrationWidgetState();
}

class _ErrorIllustrationWidgetState extends State<ErrorIllustrationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _getAnimationDuration(),
      vsync: this,
    );

    _scaleAnimation = _createScaleAnimation();
    _rotationAnimation = _createRotationAnimation();

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Duration _getAnimationDuration() {
    switch (widget.ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 800);
      case AgeGroup.middle:
        return const Duration(milliseconds: 1000);
      case AgeGroup.older:
        return const Duration(milliseconds: 1200);
    }
  }

  Animation<double> _createScaleAnimation() {
    switch (widget.ageGroup) {
      case AgeGroup.young:
        // Big bouncy animation for young kids
        return Tween<double>(begin: 0.9, end: 1.1).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
      case AgeGroup.middle:
        // Moderate bounce for middle kids
        return Tween<double>(begin: 0.95, end: 1.05).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
      case AgeGroup.older:
        // Subtle animation for older kids
        return Tween<double>(begin: 0.98, end: 1.02).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
    }
  }

  Animation<double> _createRotationAnimation() {
    switch (widget.ageGroup) {
      case AgeGroup.young:
        // Gentle wiggle for young kids
        return Tween<double>(begin: -0.05, end: 0.05).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
      case AgeGroup.middle:
        // Slight wiggle for middle kids
        return Tween<double>(begin: -0.03, end: 0.03).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
      case AgeGroup.older:
        // Very subtle wiggle for older kids
        return Tween<double>(begin: -0.01, end: 0.01).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getBackgroundColor(context),
                boxShadow: [
                  BoxShadow(
                    color: _getShadowColor(context),
                    blurRadius: widget.ageGroup == AgeGroup.young ? 20 : 10,
                    spreadRadius: widget.ageGroup == AgeGroup.young ? 5 : 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.emoji,
                  style: TextStyle(
                    fontSize: widget.size * 0.5,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getBackgroundColor(BuildContext context) {
    final theme = Theme.of(context);
    final colors = widget.ageGroup.colors;

    switch (widget.ageGroup) {
      case AgeGroup.young:
        // Bright, cheerful background for young kids
        return colors.error.withOpacity(0.1);
      case AgeGroup.middle:
        // Balanced background for middle kids
        return colors.warning.withOpacity(0.15);
      case AgeGroup.older:
        // Subtle background for older kids
        return theme.colorScheme.errorContainer;
    }
  }

  Color _getShadowColor(BuildContext context) {
    final colors = widget.ageGroup.colors;

    switch (widget.ageGroup) {
      case AgeGroup.young:
        return colors.error.withOpacity(0.3);
      case AgeGroup.middle:
        return colors.warning.withOpacity(0.2);
      case AgeGroup.older:
        return colors.shadow.withOpacity(0.1);
    }
  }
}
