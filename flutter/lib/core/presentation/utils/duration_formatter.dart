/// Utility functions for formatting Duration objects in the UI layer
class DurationFormatter {
  /// Format duration as HH:MM:SS when >= 1 hour, otherwise MM:SS
  static String format(Duration duration) {
    if (duration.inHours >= 1) {
      final hours = duration.inHours.toString().padLeft(2, '0');
      final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
      final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    } else {
      final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
      final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$minutes:$seconds';
    }
  }
}
