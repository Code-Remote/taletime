import 'package:equatable/equatable.dart';

/// Domain entity representing a country.
///
/// This entity contains the core country information used throughout
/// the application for localization and content filtering.
class Country extends Equatable {
  const Country({required this.code, required this.name, required this.flagUrl, required this.channelId});

  /// ISO 3166-1 alpha-2 country code (e.g., 'NL', 'BE', 'DE')
  final String code;

  /// Display name of the country (localized)
  final String name;

  final String flagUrl;

  final int channelId;

  @override
  List<Object?> get props => [code, name, flagUrl, channelId];
}
