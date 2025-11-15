import 'package:flutter/material.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/widgets/error_illustration_widget.dart';
import 'package:taletime/core/theme/app_colors.dart';

/// Reusable widget for displaying error states with age-appropriate messages
///
/// Features:
/// - Age-appropriate error messages
/// - Animated error illustrations
/// - Optional retry button
/// - Configurable actions
///
/// Usage:
/// ```dart
/// if (state.hasError && state.exception != null) {
///   return ErrorStateWidget(
///     exception: state.exception!,
///     ageGroup: currentAgeGroup,
///     onRetry: () => cubit.handleRetry(),
///   );
/// }
/// ```
class ErrorStateWidget extends StatelessWidget {
  final AppException exception;
  final AgeGroup ageGroup;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final String? customMessage;
  final bool showIllustration;
  final bool showRetryButton;
  final EdgeInsetsGeometry? padding;

  const ErrorStateWidget({
    super.key,
    required this.exception,
    required this.ageGroup,
    this.onRetry,
    this.onDismiss,
    this.customMessage,
    this.showIllustration = true,
    this.showRetryButton = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return Container(
      padding: padding ?? const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error illustration
            if (showIllustration) ...[
              ErrorIllustrationWidget(
                emoji: exception.getErrorEmoji(),
                ageGroup: ageGroup,
                size: _getIllustrationSize(),
              ),
              SizedBox(height: _getSpacing()),
            ],

            // Error title
            Text(
              exception.getErrorTitle(ageGroup: ageGroup),
              style: _getTitleStyle(theme),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: _getSpacing() * 0.5),

            // Error description
            Text(
              customMessage ?? exception.getErrorDescription(ageGroup: ageGroup),
              style: _getDescriptionStyle(theme),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: _getSpacing() * 1.5),

            // Action buttons
            Wrap(
              spacing: 12.0,
              runSpacing: 12.0,
              alignment: WrapAlignment.center,
              children: [
                if (showRetryButton && onRetry != null)
                  _buildRetryButton(theme, colors),
                if (onDismiss != null)
                  _buildDismissButton(theme, colors),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRetryButton(ThemeData theme, AgeGroupColors colors) {
    return ElevatedButton.icon(
      onPressed: onRetry,
      icon: Icon(_getRetryIcon()),
      label: Text(_getRetryButtonText()),
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        padding: EdgeInsets.symmetric(
          horizontal: _getButtonPadding(),
          vertical: 12.0,
        ),
        textStyle: _getButtonTextStyle(theme),
        elevation: ageGroup == AgeGroup.young ? 8 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_getBorderRadius()),
        ),
      ),
    );
  }

  Widget _buildDismissButton(ThemeData theme, AgeGroupColors colors) {
    return OutlinedButton.icon(
      onPressed: onDismiss,
      icon: const Icon(Icons.close),
      label: Text(_getDismissButtonText()),
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onBackground,
        side: BorderSide(color: colors.divider),
        padding: EdgeInsets.symmetric(
          horizontal: _getButtonPadding(),
          vertical: 12.0,
        ),
        textStyle: _getButtonTextStyle(theme),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_getBorderRadius()),
        ),
      ),
    );
  }

  // Age-appropriate sizing and spacing
  double _getIllustrationSize() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 100.0;
      case AgeGroup.middle:
        return 80.0;
      case AgeGroup.older:
        return 70.0;
    }
  }

  double _getSpacing() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 24.0;
      case AgeGroup.middle:
        return 20.0;
      case AgeGroup.older:
        return 16.0;
    }
  }

  double _getBorderRadius() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 16.0;
      case AgeGroup.middle:
        return 12.0;
      case AgeGroup.older:
        return 8.0;
    }
  }

  double _getButtonPadding() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 24.0;
      case AgeGroup.middle:
        return 20.0;
      case AgeGroup.older:
        return 16.0;
    }
  }

  // Age-appropriate text styles
  TextStyle _getTitleStyle(ThemeData theme) {
    final baseStyle = theme.textTheme.headlineSmall ?? const TextStyle();

    switch (ageGroup) {
      case AgeGroup.young:
        return baseStyle.copyWith(
          fontSize: 24.0,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onBackground,
        );
      case AgeGroup.middle:
        return baseStyle.copyWith(
          fontSize: 22.0,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onBackground,
        );
      case AgeGroup.older:
        return baseStyle.copyWith(
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onBackground,
        );
    }
  }

  TextStyle _getDescriptionStyle(ThemeData theme) {
    final baseStyle = theme.textTheme.bodyLarge ?? const TextStyle();

    switch (ageGroup) {
      case AgeGroup.young:
        return baseStyle.copyWith(
          fontSize: 18.0,
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.onBackground.withOpacity(0.8),
          height: 1.4,
        );
      case AgeGroup.middle:
        return baseStyle.copyWith(
          fontSize: 16.0,
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.onBackground.withOpacity(0.8),
          height: 1.4,
        );
      case AgeGroup.older:
        return baseStyle.copyWith(
          fontSize: 14.0,
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.onBackground.withOpacity(0.7),
          height: 1.5,
        );
    }
  }

  TextStyle _getButtonTextStyle(ThemeData theme) {
    switch (ageGroup) {
      case AgeGroup.young:
        return const TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
        );
      case AgeGroup.middle:
        return const TextStyle(
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
        );
      case AgeGroup.older:
        return const TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        );
    }
  }

  // Age-appropriate button text
  String _getRetryButtonText() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'Try Again';
      case AgeGroup.middle:
        return 'Retry';
      case AgeGroup.older:
        return 'Try Again';
    }
  }

  String _getDismissButtonText() {
    switch (ageGroup) {
      case AgeGroup.young:
        return 'Go Back';
      case AgeGroup.middle:
        return 'Cancel';
      case AgeGroup.older:
        return 'Dismiss';
    }
  }

  IconData _getRetryIcon() {
    switch (ageGroup) {
      case AgeGroup.young:
        return Icons.refresh_rounded;
      case AgeGroup.middle:
        return Icons.refresh;
      case AgeGroup.older:
        return Icons.replay;
    }
  }
}

/// Compact error widget for inline error display (e.g., in forms)
class CompactErrorWidget extends StatelessWidget {
  final AppException exception;
  final AgeGroup ageGroup;
  final VoidCallback? onRetry;

  const CompactErrorWidget({
    super.key,
    required this.exception,
    required this.ageGroup,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ageGroup.colors;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: colors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: colors.error.withOpacity(0.3),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Text(
            exception.getErrorEmoji(),
            style: const TextStyle(fontSize: 20.0),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              exception.getErrorDescription(ageGroup: ageGroup),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.error,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8.0),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
              color: colors.error,
              iconSize: 20.0,
            ),
          ],
        ],
      ),
    );
  }
}
