import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  double _textSize = 24; // Default font size changed to 24
  String _language = 'English';
  Locale _locale = Locale('en');

  double get textSize => _textSize;
  String get language => _language;
  Locale get locale => _locale;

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
