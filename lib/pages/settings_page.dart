import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:medicine_tracker/pages/profile_page.dart';
import 'package:medicine_tracker/services/localization_service.dart';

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

class SettingsPage extends StatefulWidget {
  String name;
  String age;
  String gender;
  final bool isCaretaker;

  SettingsPage({
    required this.name,
    required this.age,
    required this.gender,
    required this.isCaretaker,
  });

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations?.translate('settings') ?? 'Settings',
          style: TextStyle(fontSize: settings.textSize),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Card
            GestureDetector(
              onTap: () async {
                final updatedProfile = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(
                      isCaretaker: widget.isCaretaker,
                      name: widget.name,
                      age: widget.age,
                      gender: widget.gender,
                    ),
                  ),
                );

                if (updatedProfile != null) {
                  setState(() {
                    widget.name = updatedProfile['name'];
                    widget.age = updatedProfile['age'];
                    widget.gender = updatedProfile['gender'];
                  });
                }
              },
              child: Card(
                color: Colors.grey[350], // Darker grey
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[400]!, width: 1), // Subtle border
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
                  child: Row(
                    children: [
                      // Profile Avatar (30% of the card width)
                      Expanded(
                        flex: 3,
                        child: CircleAvatar(
                          radius: 40,
                          child: Icon(Icons.person, size: 40),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Profile Info (70% of the card width)
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              style: TextStyle(
                                fontSize: settings.textSize,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Age: ${widget.age}  |  Gender: ${widget.gender}",
                              style: TextStyle(fontSize: settings.textSize * 0.8),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey[400], // Slightly darker grey for the tag
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.isCaretaker ? "Caretaker" : "Elderly",
                                style: TextStyle(
                                  fontSize: settings.textSize * 0.8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Settings Cards (Font Size & Language)
            Row(
              children: [
                // Font Size Card
                Expanded(
                  child: Card(
                    color: Colors.grey[350], // Darker grey
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[400]!, width: 1), // Subtle border
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            localizations?.translate('font_size') ?? 'Font Size',
                            style: TextStyle(fontSize: settings.textSize, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<double>(
                            isExpanded: true,
                            value: settings.textSize,
                            items: [24, 28, 30].map((size) {
                              return DropdownMenuItem<double>(
                                value: size.toDouble(),
                                child: Text(size.toString(), style: TextStyle(fontSize: settings.textSize)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                settings.setTextSize(value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Language Card
                Expanded(
                  child: Card(
                    color: Colors.grey[350], // Darker grey
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[400]!, width: 1), // Subtle border
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            localizations?.translate('language') ?? 'Language',
                            style: TextStyle(fontSize: settings.textSize, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: settings.language,
                            items: ['English', 'Thai'].map((lang) {
                              return DropdownMenuItem<String>(
                                value: lang,
                                child: Text(lang, style: TextStyle(fontSize: settings.textSize)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                settings.setLanguage(value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
