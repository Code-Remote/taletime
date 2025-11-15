import 'package:equatable/equatable.dart';

/// Domain entity for Settings
///
/// ⚠️ IMPORTANT: This is a PURE domain entity - keep it independent from the data layer!
/// - NO JSON serialization logic (fromJson/toJson)
/// - NO API-specific fields or metadata
/// - Focus on business logic and domain concepts only
/// - Use business-appropriate types (DateTime, double, etc., not Strings)
///
/// This entity is immutable and extends Equatable for value comparison.
/// The data layer's model will handle conversion to/from this entity.
class Settings extends Equatable {
  const Settings({
    required this.id,
    // TODO: Add your entity properties here
    // Use business-appropriate types: DateTime, double, enums, value objects, etc.
    // Examples:
    // required this.name,
    // required this.createdAt,  // DateTime, not String
    // required this.price,      // double, not String
  });

  final String id;
  // TODO: Declare your entity properties here
  // final String name;
  // final DateTime createdAt;
  // final double price;

  @override
  List<Object?> get props => [
    id,
    // TODO: Add your entity properties to props
  ];
}
