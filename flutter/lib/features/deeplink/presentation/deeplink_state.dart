part of 'deeplink_cubit.dart';

/// State definition for Deeplink management
///
/// Immutable state with copyWith pattern.
/// Extends Equatable for value comparison in BLoC rebuilds.
class DeeplinkState extends Equatable {
  const DeeplinkState({
    this.isProcessing = false,
    this.currentDeeplink,
    this.lastProcessedDeeplink,
    this.deeplinkHistory = const [],
    this.error,
    this.hasNavigated = false,
  });

  /// Whether a deeplink is currently being processed
  final bool isProcessing;

  /// The current deeplink being handled
  final DeeplinkEntity? currentDeeplink;

  /// The last successfully processed deeplink
  final DeeplinkEntity? lastProcessedDeeplink;

  /// History of processed deeplinks
  final List<DeeplinkEntity> deeplinkHistory;

  /// Error that occurred during deeplink processing
  final String? error;

  /// Whether navigation has been triggered for the current deeplink
  final bool hasNavigated;

  DeeplinkState copyWith({
    bool? isProcessing,
    DeeplinkEntity? currentDeeplink,
    DeeplinkEntity? lastProcessedDeeplink,
    List<DeeplinkEntity>? deeplinkHistory,
    String? error,
    bool? hasNavigated,
  }) {
    return DeeplinkState(
      isProcessing: isProcessing ?? this.isProcessing,
      currentDeeplink: currentDeeplink ?? this.currentDeeplink,
      lastProcessedDeeplink: lastProcessedDeeplink ?? this.lastProcessedDeeplink,
      deeplinkHistory: deeplinkHistory ?? this.deeplinkHistory,
      error: error,
      hasNavigated: hasNavigated ?? this.hasNavigated,
    );
  }

  @override
  List<Object?> get props => [
    isProcessing,
    currentDeeplink,
    lastProcessedDeeplink,
    deeplinkHistory,
    error,
    hasNavigated,
  ];
}
