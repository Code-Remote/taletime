import 'package:taletime/features/notifications/domain/entities/notifications.dart';

/// Data model for Notifications
///
/// Separate from domain entity for true Clean Architecture separation.
/// Handles JSON serialization/deserialization.
/// Can have different properties/types than entity (e.g., API metadata, String vs DateTime).
/// Provides conversion methods: toEntity() and fromEntity().
class NotificationsModel {
  const NotificationsModel({
    required this.id,
    // TODO: Add your model properties here
    // NOTE: Properties can differ from entity (different types, extra API fields, etc.)
  });

  /// Model properties - declare each property explicitly
  final String id;
  // TODO: Add your property declarations here
  // Examples:
  // final String? apiVersion;        // API-specific field not in entity
  // final String createdAt;          // String in model, DateTime in entity
  // final Map<String, dynamic>? meta; // Extra API metadata

  /// JSON deserialization from API responses
  ///
  /// Maps API response fields to model properties.
  /// Keep types as received from API (e.g., String for dates/numbers).
  factory NotificationsModel.fromJson(Map<String, dynamic> json) {
    return NotificationsModel(
      id: json['id'] as String,
      // TODO: Map JSON fields from API response
      // Examples:
      // name: json['name'] as String,
      // createdAt: json['created_at'] as String,  // Keep as String
      // apiVersion: json['api_version'] as String?,
      // meta: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// JSON serialization for API requests
  ///
  /// Converts model to JSON for API requests. Include only fields the API expects.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      // TODO: Map model properties to JSON fields
      // Examples:
      // 'name': name,
      // 'created_at': createdAt,
      // Use conditional inclusion for optional fields:
      // if (apiVersion != null) 'api_version': apiVersion,
      // if (meta != null) 'metadata': meta,
    };
  }

  /// Convert model to domain entity
  ///
  /// This is where you handle type conversions and mapping between data and domain layers.
  /// Examples: String → DateTime, String → double, flattening nested objects, etc.
  Notifications toEntity() {
    return Notifications(
      id: id,
      // TODO: Map model properties to entity properties
      // Handle type conversions here:
      // createdAt: DateTime.parse(createdAt),
      // price: double.parse(price),
      // Note: API-specific fields (apiVersion, meta, etc.) are not passed to entity
    );
  }

  /// Create model from domain entity
  ///
  /// Reverse conversion: entity → model. Handle reverse type conversions here.
  static NotificationsModel fromEntity(Notifications entity) {
    return NotificationsModel(
      id: entity.id,
      // TODO: Map entity properties to model properties
      // Handle reverse type conversions:
      // createdAt: entity.createdAt.toIso8601String(),
      // price: entity.price.toString(),
      // Note: API-specific fields remain null/default when creating from entity
    );
  }
}
