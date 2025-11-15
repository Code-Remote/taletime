import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Celebration animation widget that displays floating confetti/stars
class CelebrationAnimation extends StatelessWidget {
  const CelebrationAnimation({
    required this.controller,
    required this.ageGroup,
    super.key,
  });

  final AnimationController controller;
  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _CelebrationPainter(
              animation: controller.value,
              ageGroup: ageGroup,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter({
    required this.animation,
    required this.ageGroup,
  }) : random = math.Random(42); // Fixed seed for consistent animation

  final double animation;
  final AgeGroup ageGroup;
  final math.Random random;

  // Number of particles based on age group
  int get particleCount {
    switch (ageGroup) {
      case AgeGroup.young:
        return 30; // More particles for younger children
      case AgeGroup.middle:
        return 20;
      case AgeGroup.older:
        return 15; // Fewer, more subtle particles
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (animation == 0) return;

    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < particleCount; i++) {
      _drawParticle(canvas, size, paint, i);
    }
  }

  void _drawParticle(Canvas canvas, Size size, Paint paint, int index) {
    // Use index to generate consistent random values for each particle
    final seedX = index * 13;
    final seedY = index * 17;
    final seedSize = index * 19;
    final seedRotation = index * 23;

    // Particle starting position (spread across top of screen)
    final startX = size.width * ((seedX % 100) / 100.0);
    final startY = -20.0;

    // Fall distance and horizontal drift
    final fallDistance = size.height * 1.2;
    final drift = (size.width * 0.1) * ((seedY % 100 - 50) / 50.0);

    // Current position based on animation progress
    final currentX = startX + drift * animation;
    final currentY = startY + fallDistance * animation;

    // Fade out as animation progresses
    final opacity = (1.0 - animation).clamp(0.0, 1.0);

    // Particle size based on age group
    final particleSize = _getParticleSize(seedSize);

    // Rotation
    final rotation = ((seedRotation % 360) / 360.0) * math.pi * 2 * animation * 3;

    // Color based on age group
    final color = _getParticleColor(index).withOpacity(opacity);

    paint.color = color;

    canvas.save();
    canvas.translate(currentX, currentY);
    canvas.rotate(rotation);

    // Draw different shapes based on age group
    _drawParticleShape(canvas, paint, particleSize, index);

    canvas.restore();
  }

  double _getParticleSize(int seed) {
    final baseSize = {
      AgeGroup.young: 12.0,
      AgeGroup.middle: 10.0,
      AgeGroup.older: 8.0,
    }[ageGroup]!;

    final variation = ((seed % 100) / 100.0) * baseSize * 0.5;
    return baseSize + variation;
  }

  Color _getParticleColor(int index) {
    final colors = ageGroup.colors;
    final colorList = [
      colors.primary,
      colors.secondary,
      colors.tertiary,
      colors.primaryVariant,
      colors.secondaryVariant,
    ];

    return colorList[index % colorList.length];
  }

  void _drawParticleShape(Canvas canvas, Paint paint, double size, int index) {
    final shapeType = index % 3;

    switch (shapeType) {
      case 0:
        // Star shape
        _drawStar(canvas, paint, size);
        break;
      case 1:
        // Circle
        canvas.drawCircle(Offset.zero, size / 2, paint);
        break;
      case 2:
        // Square
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: size, height: size),
          paint,
        );
        break;
    }
  }

  void _drawStar(Canvas canvas, Paint paint, double size) {
    const points = 5;
    final angle = (math.pi * 2) / points;
    final halfAngle = angle / 2;
    final outerRadius = size / 2;
    final innerRadius = outerRadius * 0.4;

    final path = Path();

    for (var i = 0; i < points; i++) {
      final outerAngle = i * angle - math.pi / 2;
      final innerAngle = outerAngle + halfAngle;

      if (i == 0) {
        path.moveTo(
          outerRadius * math.cos(outerAngle),
          outerRadius * math.sin(outerAngle),
        );
      } else {
        path.lineTo(
          outerRadius * math.cos(outerAngle),
          outerRadius * math.sin(outerAngle),
        );
      }

      path.lineTo(
        innerRadius * math.cos(innerAngle),
        innerRadius * math.sin(innerAngle),
      );
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CelebrationPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
