import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Stores the Settings screen choices on the phone as a single JSON blob.
class SettingsRepository {
  SettingsRepository({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const _settingsKey = 'dailymate.settings.v1';

  Future<AppSettings> readSettings() async {
    final prefs = await _preferences();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return const AppSettings();
      return AppSettings.fromJson(decoded);
    } on FormatException {
      return const AppSettings();
    }
  }

  Future<void> writeSettings(AppSettings settings) async {
    final prefs = await _preferences();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
