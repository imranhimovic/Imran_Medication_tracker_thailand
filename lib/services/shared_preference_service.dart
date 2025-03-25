import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static final SettingsService _instance = SettingsService._internal();

  factory SettingsService() {
    return _instance;
  }

  SettingsService._internal();

  Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  /// Generic method to save data
  Future<void> save<T>(String key, T value) async {
    final prefs = await _prefs;
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is List<String>) {
      await prefs.setStringList(key, value);
    } else {
      throw ArgumentError("Unsupported type: ${value.runtimeType}");
    }
  }

  /// Generic method to retrieve data
  Future<T?> get<T>(String key) async {
    final prefs = await _prefs;
    if (T == String) {
      return prefs.getString(key) as T?;
    } else if (T == int) {
      return prefs.getInt(key) as T?;
    } else if (T == bool) {
      return prefs.getBool(key) as T?;
    } else if (T == double) {
      return prefs.getDouble(key) as T?;
    } else if (T == List<String>) {
      return prefs.getStringList(key) as T?;
    } else {
      throw ArgumentError("Unsupported type: $T");
    }
  }

  /// Remove a specific setting
  Future<void> removeSetting(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }

  /// Clear all settings
  Future<void> clearSettings() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
