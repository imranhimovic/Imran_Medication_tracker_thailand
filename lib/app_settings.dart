import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/shared_preference_service.dart';

class AppSettings extends ChangeNotifier {
  double _textSize = 24; // Default font size
  String _language = 'en'; // Store language as code ('en' or 'th')
  Locale _locale = Locale('en');

  double get textSize => _textSize;
  String get language => _language;
  Locale get locale => _locale;

  final SettingsService _prefs = SettingsService();

  AppSettings() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _textSize = await _prefs.get<double>('textSize') ?? 24;
    _language = await _prefs.get<String>('language') ?? 'en';
    _locale = Locale(_language);
    notifyListeners();
  }

  Future<void> setTextSize(double value) async {
    print("changing text");

    _textSize = value;
    await _prefs.save('textSize', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    print("changing lang");
    print(value);
    _language = value;
    _locale = Locale(value);
    await _prefs.save('language', value);
    notifyListeners();
  }
}