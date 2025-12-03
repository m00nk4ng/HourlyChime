import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserPreferenceDataSource {
  static const String _keyUserPreference = 'user_preference';

  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  Future<void> saveUserPreference(Map<String, dynamic> userPreference) async {
    await prefs.setString(_keyUserPreference, jsonEncode(userPreference));
  }

  Future<Map<String, dynamic>> readUserPreference() async =>
      await json.decode(await prefs.getString(_keyUserPreference) ?? '{}');
}
