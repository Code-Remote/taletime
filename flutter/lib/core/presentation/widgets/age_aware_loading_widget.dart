import 'package:flutter/material.dart';
import 'package:taletime/core/domain/entities/age_group.dart';
import 'package:taletime/core/theme/theme.dart';

/// Age-appropriate loading animation widget
///
/// Displays different loading animations based on the user's age group:
/// - Ages 3-5: Bouncing colorful circles (playful and engaging)
/// - Ages 6-8: Spinning stars with trail effect (fun and dynamic)
/// - Ages 9-12: Smooth circular progress (clean and mature)
///
/// Usage:
/// ```dart
/// AgeAwareLoadingWidget(
///   ageGroup: AgeGroup.ages6to8,
///   size: 80,
///   message: "Creating your story...",
/// )
/// ```
class AgeAwareLoadingWidget extends StatefulWidget {
  final AgeGroup ageGroup;
  final double size;
  final String? message;
  final Color? color;

  const AgeAwareLoadingWidget({
    super.key,
    required this.ageGroup,
    this.size = 60,
    this.message,
    this.color,
  });

  @override
  State<AgeAwareLoadingWidget> createState() => _AgeAwareLoadingWidgetState();
}

class _AgeAwareLoadingWidgetState extends State<AgeAwareLoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _getAnimationDuration(),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Duration _getAnimationDuration() {
    switch (widget.ageGroup) {
      case AgeGroup.ages3to5:
        return const Duration(milliseconds: 800); // Faster, more playful
      case AgeGroup.ages6to8:
        return const Duration(milliseconds: 1200); // Medium speed
      case AgeGroup.ages9to12:
        return const Duration(milliseconds: 1500); // Slower, more refined
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: _buildAnimation(),
        ),
        if (widget.message != null) ...[
          SizedBox(height: AppSpacing.md),
          Text(
            widget.message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: widget.color ??
                      AgeGroupColors.getPrimaryColor(
                        widget.ageGroup,
                        context,
                      ),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildAnimation() {
    switch (widget.ageGroup) {
      case AgeGroup.ages3to5:
        return _buildBouncingCircles();
      case AgeGroup.ages6to8:
        return _buildSpinningStars();
      case AgeGroup.ages9to12:
        return _buildSmoothProgress();
    }
  }

  /// Bouncing colorful circles for ages 3-5
  Widget _buildBouncingCircles() {
    final colors = [
      AgeGroupColors.getPrimaryColor(widget.ageGroup, context),
      AgeGroupColors.getSecondaryColor(widget.ageGroup, context),
      AgeGroupColors.getAccentColor(widget.ageGroup, context),
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (index) {
            final delay = index * 0.15;
            final value = (_controller.value + delay) % 1.0;
            final bounce = (1 - (value * 2 - 1).abs()) * 20;

            return Transform.translate(
              offset: Offset(0, -bounce),
              child: Container(
                width: widget.size / 5,
                height: widget.size / 5,
                decoration: BoxDecoration(
                  color: colors[index],
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors[index].withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  /// Spinning stars for ages 6-8
  Widget _buildSpinningStars() {
    final color =
        widget.color ?? AgeGroupColors.getPrimaryColor(widget.ageGroup, context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: List.generate(8, (index) {
            final angle = (index / 8) * 2 * 3.14159;
            final radius = widget.size / 3;
            final x = radius * (angle + _controller.value * 2 * 3.14159).cos();
            final y = radius * (angle + _controller.value * 2 * 3.14159).sin();
            final opacity = (1 - index / 8).clamp(0.2, 1.0);

            return Transform.translate(
              offset: Offset(x, y),
              child: Opacity(
                opacity: opacity,
                child: Icon(
                  Icons.star,
                  color: color,
                  size: widget.size / 6,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  /// Smooth circular progress for ages 9-12
  Widget _buildSmoothProgress() {
    final color =
        widget.color ?? AgeGroupColors.getPrimaryColor(widget.ageGroup, context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _CircularProgressPainter(
            progress: _controller.value,
            color: color,
            backgroundColor: color.withOpacity(0.2),
          ),
        );
      },
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - 2, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 2),
      -3.14159 / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
