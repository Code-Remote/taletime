import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Spacing and padding constants for TaleTime app
class AppSpacing {
  AppSpacing._();

  // Base spacing unit
  static const double unit = 8.0;

  // Common spacing values
  static const double xxs = unit * 0.5;  // 4
  static const double xs = unit;         // 8
  static const double sm = unit * 1.5;   // 12
  static const double md = unit * 2;     // 16
  static const double lg = unit * 3;     // 24
  static const double xl = unit * 4;     // 32
  static const double xxl = unit * 5;    // 40
  static const double xxxl = unit * 6;   // 48

  // Screen padding based on age group
  static EdgeInsets screenPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.all(lg);
      case AgeGroup.middle:
        return const EdgeInsets.all(md);
      case AgeGroup.older:
        return const EdgeInsets.all(sm);
    }
  }

  // Card padding based on age group
  static EdgeInsets cardPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.all(md);
      case AgeGroup.middle:
        return const EdgeInsets.all(sm);
      case AgeGroup.older:
        return const EdgeInsets.all(xs);
    }
  }

  // List item padding
  static EdgeInsets listItemPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.symmetric(horizontal: md, vertical: sm);
      case AgeGroup.middle:
        return const EdgeInsets.symmetric(horizontal: sm, vertical: xs);
      case AgeGroup.older:
        return const EdgeInsets.symmetric(horizontal: xs, vertical: xxs);
    }
  }

  // Dialog padding
  static EdgeInsets dialogPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.all(xl);
      case AgeGroup.middle:
        return const EdgeInsets.all(lg);
      case AgeGroup.older:
        return const EdgeInsets.all(md);
    }
  }

  // Button spacing between elements
  static double buttonSpacing(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return lg;
      case AgeGroup.middle:
        return md;
      case AgeGroup.older:
        return sm;
    }
  }

  // Grid spacing
  static double gridSpacing(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return md;
      case AgeGroup.middle:
        return sm;
      case AgeGroup.older:
        return xs;
    }
  }

  // Icon sizes based on age group
  static double iconSize(AgeGroup ageGroup, {IconSizeType type = IconSizeType.medium}) {
    final baseSizes = {
      AgeGroup.young: {
        IconSizeType.small: 24.0,
        IconSizeType.medium: 32.0,
        IconSizeType.large: 48.0,
        IconSizeType.xlarge: 64.0,
      },
      AgeGroup.middle: {
        IconSizeType.small: 20.0,
        IconSizeType.medium: 28.0,
        IconSizeType.large: 40.0,
        IconSizeType.xlarge: 56.0,
      },
      AgeGroup.older: {
        IconSizeType.small: 16.0,
        IconSizeType.medium: 24.0,
        IconSizeType.large: 32.0,
        IconSizeType.xlarge: 48.0,
      },
    };

    return baseSizes[ageGroup]![type]!;
  }

  // Avatar sizes
  static double avatarRadius(AgeGroup ageGroup, {AvatarSize size = AvatarSize.medium}) {
    final radiusSizes = {
      AgeGroup.young: {
        AvatarSize.small: 32.0,
        AvatarSize.medium: 48.0,
        AvatarSize.large: 64.0,
      },
      AgeGroup.middle: {
        AvatarSize.small: 28.0,
        AvatarSize.medium: 40.0,
        AvatarSize.large: 56.0,
      },
      AgeGroup.older: {
        AvatarSize.small: 24.0,
        AvatarSize.medium: 32.0,
        AvatarSize.large: 48.0,
      },
    };

    return radiusSizes[ageGroup]![size]!;
  }

  // Story-specific spacing
  static const double storyImageHeight = 300.0;
  static const double storyImageHeightExpanded = 400.0;

  static EdgeInsets storyTextPadding(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const EdgeInsets.all(lg);
      case AgeGroup.middle:
        return const EdgeInsets.all(md);
      case AgeGroup.older:
        return const EdgeInsets.all(sm);
    }
  }

  static double storyTextBalloonRadius(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 24.0;
      case AgeGroup.middle:
        return 20.0;
      case AgeGroup.older:
        return 16.0;
    }
  }

  // Character selection grid
  static int characterGridCrossAxisCount(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 2;
      case AgeGroup.middle:
        return 3;
      case AgeGroup.older:
        return 4;
    }
  }

  static double characterGridAspectRatio(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 0.8;
      case AgeGroup.middle:
        return 0.9;
      case AgeGroup.older:
        return 1.0;
    }
  }

  // Safe area padding
  static EdgeInsets safeAreaPadding({
    bool top = true,
    bool bottom = true,
    bool left = true,
    bool right = true,
  }) {
    return EdgeInsets.only(
      top: top ? md : 0,
      bottom: bottom ? md : 0,
      left: left ? xs : 0,
      right: right ? xs : 0,
    );
  }

  // Minimum touch target size (accessibility)
  static const double minTouchTarget = 48.0;
  static const double minTouchTargetYoung = 56.0;

  // Border radius values
  static double borderRadius(AgeGroup ageGroup, {RadiusSize size = RadiusSize.medium}) {
    final radiusSizes = {
      AgeGroup.young: {
        RadiusSize.small: 12.0,
        RadiusSize.medium: 20.0,
        RadiusSize.large: 28.0,
        RadiusSize.xlarge: 36.0,
      },
      AgeGroup.middle: {
        RadiusSize.small: 8.0,
        RadiusSize.medium: 16.0,
        RadiusSize.large: 24.0,
        RadiusSize.xlarge: 32.0,
      },
      AgeGroup.older: {
        RadiusSize.small: 6.0,
        RadiusSize.medium: 12.0,
        RadiusSize.large: 18.0,
        RadiusSize.xlarge: 24.0,
      },
    };

    return radiusSizes[ageGroup]![size]!;
  }

  // Elevation values
  static double elevation(AgeGroup ageGroup, {ElevationLevel level = ElevationLevel.medium}) {
    final elevationLevels = {
      AgeGroup.young: {
        ElevationLevel.none: 0.0,
        ElevationLevel.low: 4.0,
        ElevationLevel.medium: 8.0,
        ElevationLevel.high: 16.0,
      },
      AgeGroup.middle: {
        ElevationLevel.none: 0.0,
        ElevationLevel.low: 2.0,
        ElevationLevel.medium: 4.0,
        ElevationLevel.high: 8.0,
      },
      AgeGroup.older: {
        ElevationLevel.none: 0.0,
        ElevationLevel.low: 1.0,
        ElevationLevel.medium: 2.0,
        ElevationLevel.high: 4.0,
      },
    };

    return elevationLevels[ageGroup]![level]!;
  }

  // Bottom sheet heights
  static double bottomSheetHeight(AgeGroup ageGroup, {SheetSize size = SheetSize.medium}) {
    final sheetSizes = {
      SheetSize.small: 0.25,
      SheetSize.medium: 0.5,
      SheetSize.large: 0.75,
      SheetSize.full: 0.9,
    };

    return sheetSizes[size]!;
  }

  // Divider thickness
  static double dividerThickness(AgeGroup ageGroup) {
    switch (ageGroup) {
      case AgeGroup.young:
        return 2.0;
      case AgeGroup.middle:
        return 1.5;
      case AgeGroup.older:
        return 1.0;
    }
  }
}

// Enums for size types
enum IconSizeType { small, medium, large, xlarge }
enum AvatarSize { small, medium, large }
enum RadiusSize { small, medium, large, xlarge }
enum ElevationLevel { none, low, medium, high }
enum SheetSize { small, medium, large, full }