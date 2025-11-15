import 'package:equatable/equatable.dart';

/// Domain entity for Deeplink
///
/// Represents a deeplink that can navigate to different parts of the app.
/// Supports various deeplink schemes and paths.
class DeeplinkEntity extends Equatable {
  const DeeplinkEntity({
    required this.uri,
    this.timestamp,
  });

  /// The original URI that was received
  final Uri uri;

  final DateTime? timestamp;


  @override
  List<Object?> get props => [
    uri,
    timestamp,
  ];
}