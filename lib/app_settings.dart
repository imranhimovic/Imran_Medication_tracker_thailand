import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/shared_preference_service.dart';

class AppSettings extends ChangeNotifier {
  double _textSize = 24; // Default font size changed to 24
  String _language = 'English';
  Locale _locale = Locale('en');

  double get textSize => _textSize;
  String get language => _language;
  Locale get locale => _locale;

  final SettingsService _prefs = SettingsService();

  AppSettings() {
    _loadSettings();
  }

  void _loadSettings() async {
    _textSize = await _prefs.get<double>('textSize') ?? 24;
    _language = await _prefs.get<String>('language') ?? 'English';
    _locale = (_language == 'Thai') ? Locale('th') : Locale('en');
    notifyListeners();
  }

  void setTextSize(double value) {
    _textSize = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    _language = value;
    _locale = (value == 'Thai') ? Locale('th') : Locale('en');
    notifyListeners();
  }
}