import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Animation constants for TaleTime app
class AppAnimations {
  AppAnimations._();

  // Animation durations based on age group
  static Duration duration(AgeGroup ageGroup, {AnimationSpeed speed = AnimationSpeed.normal}) {
    final baseDurations = {
      AgeGroup.young: {
        AnimationSpeed.instant: Duration.zero,
        AnimationSpeed.fast: const Duration(milliseconds: 200),
        AnimationSpeed.normal: const Duration(milliseconds: 400),
        AnimationSpeed.slow: const Duration(milliseconds: 600),
        AnimationSpeed.verySlow: const Duration(milliseconds: 1000),
      },
      AgeGroup.middle: {
        AnimationSpeed.instant: Duration.zero,
        AnimationSpeed.fast: const Duration(milliseconds: 150),
        AnimationSpeed.normal: const Duration(milliseconds: 300),
        AnimationSpeed.slow: const Duration(milliseconds: 500),
        AnimationSpeed.verySlow: const Duration(milliseconds: 800),
      },
      AgeGroup.older: {
        AnimationSpeed.instant: Duration.zero,
        AnimationSpeed.fast: const Duration(milliseconds: 100),
        AnimationSpeed.normal: const Duration(milliseconds: 200),
        AnimationSpeed.slow: const Duration(milliseconds: 350),
        AnimationSpeed.verySlow: const Duration(milliseconds: 600),
      },
    };

    return baseDurations[ageGroup]![speed]!;
  }

  // Standard animation curves
  static const Curve curveEaseIn = Curves.easeIn;
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseInOut = Curves.easeInOut;
  static const Curve curveBounce = Curves.bounceOut;
  static const Curve curveElastic = Curves.elasticOut;
  static const Curve curveLinear = Curves.linear;
  static const Curve curveFastOutSlowIn = Curves.fastOutSlowIn;

  // Age-specific preferred curves
  static Curve preferredCurve(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return Curves.bounceOut; // More playful
      case AgeGroup.middle:
        return Curves.easeOutCubic; // Smooth but energetic
      case AgeGroup.older:
        return Curves.easeInOutCubic; // More sophisticated
    }
  }

  // Page transition animation
  static PageRouteBuilder<T> pageRoute<T>({
    required Widget page,
    required AgeGroup ageGroup,
    RouteTransitionType type = RouteTransitionType.slide,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration(ageGroup, speed: AnimationSpeed.normal),
      reverseTransitionDuration: duration(ageGroup, speed: AnimationSpeed.fast),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        switch (type) {
          case RouteTransitionType.slide:
            return _slideTransition(animation, secondaryAnimation, child, ageGroup);
          case RouteTransitionType.fade:
            return _fadeTransition(animation, child);
          case RouteTransitionType.scale:
            return _scaleTransition(animation, child, ageGroup);
          case RouteTransitionType.rotation:
            return _rotationTransition(animation, child, ageGroup);
        }
      },
    );
  }

  // Slide transition
  static Widget _slideTransition(
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
    AgeGroup ageGroup,
  ) {
    final tween = Tween(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).chain(CurveTween(curve: preferredCurve(ageGroup)));

    return SlideTransition(
      position: animation.drive(tween),
      child: child,
    );
  }

  // Fade transition
  static Widget _fadeTransition(Animation<double> animation, Widget child) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }

  // Scale transition
  static Widget _scaleTransition(
    Animation<double> animation,
    Widget child,
    AgeGroup ageGroup,
  ) {
    final tween = Tween(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: preferredCurve(ageGroup)));

    return ScaleTransition(
      scale: animation.drive(tween),
      child: child,
    );
  }

  // Rotation transition
  static Widget _rotationTransition(
    Animation<double> animation,
    Widget child,
    AgeGroup ageGroup,
  ) {
    final tween = Tween(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: preferredCurve(ageGroup)));

    return RotationTransition(
      turns: animation.drive(tween),
      child: child,
    );
  }

  // Story page flip animation duration
  static Duration pageFlipDuration(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 800);
      case AgeGroup.middle:
        return const Duration(milliseconds: 600);
      case AgeGroup.older:
        return const Duration(milliseconds: 500);
    }
  }

  // Loading animation speeds
  static Duration loadingAnimationSpeed(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(seconds: 2); // Slower, more visible
      case AgeGroup.middle:
        return const Duration(milliseconds: 1500);
      case AgeGroup.older:
        return const Duration(seconds: 1);
    }
  }

  // Button press animation
  static Duration buttonPressAnimation(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 150);
      case AgeGroup.middle:
        return const Duration(milliseconds: 100);
      case AgeGroup.older:
        return const Duration(milliseconds: 50);
    }
  }

  // Celebration animation duration
  static Duration celebrationDuration(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(seconds: 3); // Longer celebration
      case AgeGroup.middle:
        return const Duration(seconds: 2);
      case AgeGroup.older:
        return const Duration(milliseconds: 1500);
    }
  }

  // Shimmer animation for loading states
  static Duration shimmerDuration(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 2000);
      case AgeGroup.middle:
        return const Duration(milliseconds: 1500);
      case AgeGroup.older:
        return const Duration(milliseconds: 1000);
    }
  }

  // Character selection animation
  static Duration characterRevealDuration(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 600);
      case AgeGroup.middle:
        return const Duration(milliseconds: 400);
      case AgeGroup.older:
        return const Duration(milliseconds: 300);
    }
  }

  // Text balloon animation
  static Duration textBalloonAnimation(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 500);
      case AgeGroup.middle:
        return const Duration(milliseconds: 350);
      case AgeGroup.older:
        return const Duration(milliseconds: 250);
    }
  }

  // Story image generation loading text
  static List<String> loadingMessages(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return [
          'Creating magic... ✨',
          'Drawing your story... 🎨',
          'Almost ready... 🌈',
          'Making it special... ⭐',
        ];
      case AgeGroup.middle:
        return [
          'Generating your adventure...',
          'Creating the scene...',
          'Building your world...',
          'Almost there...',
        ];
      case AgeGroup.older:
        return [
          'Processing...',
          'Generating content...',
          'Creating visuals...',
          'Finalizing...',
        ];
    }
  }

  // Stagger animation delays for list items
  static Duration staggerDelay(int index, AgeGroup ageGroup) {
    final baseDelay = duration(ageGroup, speed: AnimationSpeed.fast);
    return baseDelay * (index * 0.15);
  }

  // Parallax scroll factor
  static double parallaxFactor(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 0.5; // More pronounced parallax
      case AgeGroup.middle:
        return 0.3;
      case AgeGroup.older:
        return 0.2; // Subtle parallax
    }
  }

  // Hero animation duration
  static Duration heroAnimationDuration(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const Duration(milliseconds: 600);
      case AgeGroup.middle:
        return const Duration(milliseconds: 450);
      case AgeGroup.older:
        return const Duration(milliseconds: 350);
    }
  }

  // Predefined animation controllers for common use cases
  static AnimationController createController({
    required TickerProvider vsync,
    required AgeGroup ageGroup,
    AnimationSpeed speed = AnimationSpeed.normal,
    bool repeat = false,
  }) {
    final controller = AnimationController(
      duration: duration(ageGroup, speed: speed),
      vsync: vsync,
    );

    if (repeat) {
      controller.repeat();
    }

    return controller;
  }

  // Create curved animation
  static CurvedAnimation createCurvedAnimation({
    required AnimationController controller,
    required AgeGroup ageGroup,
    Curve? curve,
    Curve? reverseCurve,
  }) {
    return CurvedAnimation(
      parent: controller,
      curve: curve ?? preferredCurve(ageGroup),
      reverseCurve: reverseCurve ?? (curve ?? preferredCurve(ageGroup)).flipped,
    );
  }
}

// Animation speed enum
enum AnimationSpeed {
  instant,
  fast,
  normal,
  slow,
  verySlow,
}

// Route transition types
enum RouteTransitionType {
  slide,
  fade,
  scale,
  rotation,
}