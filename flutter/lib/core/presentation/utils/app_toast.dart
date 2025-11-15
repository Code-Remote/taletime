import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:toastification/toastification.dart';

/// Shows a toast notification with customizable title, description, and styling.
///
/// All parameters except [context] are optional with sensible defaults.
/// Use [isError] to toggle between success (green) and error (red) styling.
void showAppToast(
  BuildContext context, {
  String? title,
  String? description,
  bool? isError,
  Duration? autoCloseDuration,
  ToastificationType? type,
  IconData? icon,
  Color? iconColor,
  Color? backgroundColor,
  ToastificationStyle? style = ToastificationStyle.minimal,
}) {
  final effectiveIsError = isError ?? false;
  final effectiveType = type ?? (effectiveIsError ? ToastificationType.error : ToastificationType.success);
  final effectiveIcon = icon ?? (effectiveIsError ? Icons.error : Icons.check_circle);
  final effectiveIconColor = iconColor ?? (effectiveIsError ? Colors.red : Colors.green);
  final effectiveBackgroundColor = backgroundColor ?? (effectiveIsError ? Colors.red[50] : Colors.green[50]);

  toastification.show(
    context: context,
    title: title != null ? Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)) : null,
    description: description != null ? Text(description, style: const TextStyle()) : null,
    autoCloseDuration: autoCloseDuration ?? const Duration(seconds: 5),
    type: effectiveType,
    style: style,
    icon: Icon(effectiveIcon, color: effectiveIconColor, size: 24),
    backgroundColor: effectiveBackgroundColor,
  );
}
