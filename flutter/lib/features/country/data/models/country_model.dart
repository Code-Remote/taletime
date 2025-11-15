import 'package:taletime/features/country/domain/entities/country.dart';

/// Data model for Country that handles JSON serialization/deserialization.
///
/// This model extends the domain Country entity and adds JSON conversion
/// capabilities for API communication and local storage.
class CountryModel extends Country {
  const CountryModel({required super.channelId, required super.code, required super.name, required super.flagUrl});

  /// Creates a CountryModel from JSON data.
  ///
  /// Expected JSON structure:
  /// ```json
  /// {
  /// "channel_id": 3,
  /// "country_code": "NL",
  /// "country_name": "Nederland",
  /// "flag": "https://media.deal.nl/shipping_countries/1352211/nl-flag.png"
  /// }
  /// ```
  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
      code: json['country_code'] as String,
      name: json['country_name'] as String,
      flagUrl: json['flag'] as String,
      channelId: json['channel_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'channel_id': channelId, 'country_code': code, 'country_name': name, 'flag': flagUrl};
  }

  Country toEntity() {
    return Country(code: code, name: name, flagUrl: flagUrl, channelId: channelId);
  }

  static CountryModel fromEntity(Country country) =>
      CountryModel(code: country.code, name: country.name, flagUrl: country.flagUrl, channelId: country.channelId);
}
