import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:medicine_tracker/app_settings.dart';
import 'package:provider/provider.dart';

class LanguageCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    // Language options with associated flag icons
    final List<Map<String, dynamic>> languages = [
      {'name': 'English', 'flag': '🇬🇧'},
      {'name': 'Thai', 'flag': '🇹🇭'},
    ];

    int currentIndex = languages.indexWhere((lang) => lang['name'] == settings.language);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[600]!, width: 2), // Border added
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Left side (Language text, grey background)
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey[350],
              height: 80, // Fixed height for uniformity
              child: Center(
                child: Text(
                  localizations?.translate('language') ?? 'Language',
                  style: TextStyle(fontSize: settings.textSize, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          // Right side (Language selection feature, white background)
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              height: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Left Arrow Button
                  IconButton(
                    icon: Icon(Icons.arrow_left),
                    onPressed: currentIndex > 0
                        ? () {
                      settings.setLanguage(languages[currentIndex - 1]['name']);
                    }
                        : null, // Disable button if at first option
                  ),
                  // Current Language Display with Flag
                  Text(
                    languages[currentIndex]['flag'],
                    style: TextStyle(
                      fontSize: settings.textSize * 1.5, // Slightly larger font for visibility
                    ),
                  ),
                  // Right Arrow Button
                  IconButton(
                    icon: Icon(Icons.arrow_right),
                    onPressed: currentIndex < languages.length - 1
                        ? () {
                      settings.setLanguage(languages[currentIndex + 1]['name']);
                    }
                        : null, // Disable button if at last option
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
