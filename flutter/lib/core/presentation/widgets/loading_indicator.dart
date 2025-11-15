import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/widgets/simple_loading_indicator.dart';

/// Legacy loading indicator widget
///
/// This widget provides backward compatibility for existing code.
/// New code should use SimpleLoadingIndicator or AgeAwareLoadingWidget directly.
class LoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;

  const LoadingIndicator({
    super.key,
    this.size = 48,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SimpleLoadingIndicator(
      size: size,
      color: color,
    );
  }
}
