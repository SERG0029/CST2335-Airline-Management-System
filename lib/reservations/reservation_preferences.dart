import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

import 'reservation_models.dart';

/// Remembers the previous booking's fields using EncryptedSharedPreferences.
class ReservationPreferences {
  /// Creates the preferences wrapper, with an optional instance for tests.
  ReservationPreferences({EncryptedSharedPreferences? preferences})
      : _preferences = preferences ?? EncryptedSharedPreferences();

  /// The encrypted preferences used only for this feature's keys.
  final EncryptedSharedPreferences _preferences;

  /// The key for the last successfully created reservation's fields.
  static const _previousKey = 'armando.reservations.previous.v1';

  /// The key for this page's selected interface language.
  static const _languageKey = 'armando.reservations.language.v1';

  /// Loads the previous fields, or null when no reservation was saved yet.
  Future<Map<String, dynamic>?> loadPrevious() async {
    final value = await _preferences.getString(_previousKey);
    if (value.isEmpty) return null;
    final fields = Map<String, dynamic>.from(jsonDecode(value) as Map);
    final date = fields['travelDate'];
    final parsed = date is String ? DateTime.tryParse(date) : null;
    if (fields['name'] is! String ||
        fields['customerId'] is! int ||
        fields['flightId'] is! int ||
        parsed == null ||
        parsed.isBefore(DateTime(2000)) ||
        parsed.isAfter(DateTime(2100, 12, 31))) {
      throw const FormatException('Invalid previous reservation fields.');
    }
    return fields;
  }

  /// Saves one complete set of form fields after a successful insertion.
  Future<void> savePrevious(Reservation reservation) async {
    final saved = await _preferences.setString(
      _previousKey,
      jsonEncode({
        'name': reservation.name,
        'customerId': reservation.customerId,
        'flightId': reservation.flightId,
        'travelDate': reservation.travelDate,
      }),
    );
    if (!saved) throw StateError('Could not save the previous fields.');
  }

  /// Loads a supported language, defaulting to English.
  Future<String> loadLanguage() async {
    final language = await _preferences.getString(_languageKey);
    return language == 'fr' ? 'fr' : 'en';
  }

  /// Remembers the page's selected English or French interface.
  Future<void> saveLanguage(String language) async {
    final saved = await _preferences.setString(_languageKey, language);
    if (!saved) throw StateError('Could not save the language.');
  }
}
