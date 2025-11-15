import 'package:flutter/material.dart';
import 'package:taletime/core/domain/entities/age_group.dart';
import 'package:taletime/core/theme/theme.dart';

/// Simple loading indicator for inline use
///
/// A lightweight loading indicator suitable for buttons, cards, and inline elements.
/// Automatically adapts to the current age group context.
///
/// Usage:
/// ```dart
/// // In a button
/// ElevatedButton(
///   onPressed: isLoading ? null : handleTap,
///   child: isLoading
///     ? SimpleLoadingIndicator(size: 20)
///     : Text("Generate"),
/// )
///
/// // With custom color
/// SimpleLoadingIndicator(
///   size: 24,
///   color: Colors.white,
/// )
/// ```
class SimpleLoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const SimpleLoadingIndicator({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Loading overlay that covers the entire screen
///
/// Displays a full-screen loading overlay with age-appropriate animation
/// and optional message. Useful for blocking operations like story generation.
///
/// Usage:
/// ```dart
/// // Show loading overlay
/// if (state.isGeneratingStory)
///   const LoadingOverlay(
///     message: "Creating your magical story...",
///   )
/// ```
class LoadingOverlay extends StatelessWidget {
  final String? message;
  final AgeGroup? ageGroup;
  final bool dismissible;

  const LoadingOverlay({
    super.key,
    this.message,
    this.ageGroup,
    this.dismissible = false,
  });

  @override
  Widget build(BuildContext context) {
    // Get age group from context or use default
    final effectiveAgeGroup = ageGroup ?? AgeGroup.ages6to8;

    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Container(
          margin: EdgeInsets.all(AppSpacing.xxxl),
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSpacing.lg),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLoadingAnimation(context, effectiveAgeGroup),
              if (message != null) ...[
                SizedBox(height: AppSpacing.lg),
                Text(
                  message!,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AgeGroupColors.getPrimaryColor(
                          effectiveAgeGroup,
                          context,
                        ),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingAnimation(BuildContext context, AgeGroup ageGroup) {
    return SizedBox(
      width: 100,
      height: 100,
      child: _AnimatedLoadingIndicator(ageGroup: ageGroup),
    );
  }
}

class _AnimatedLoadingIndicator extends StatefulWidget {
  final AgeGroup ageGroup;

  const _AnimatedLoadingIndicator({required this.ageGroup});

  @override
  State<_AnimatedLoadingIndicator> createState() =>
      _AnimatedLoadingIndicatorState();
}

class _AnimatedLoadingIndicatorState extends State<_AnimatedLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AgeGroupColors.getPrimaryColor(widget.ageGroup, context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * 3.14159,
          child: CustomPaint(
            painter: _LoadingRingPainter(
              progress: _controller.value,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

class _LoadingRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _LoadingRingPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Draw arc
    final startAngle = -3.14159 / 2;
    final sweepAngle = 3.14159 * 1.5; // 270 degrees

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_LoadingRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
