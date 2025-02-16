import 'package:flutter/material.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:provider/provider.dart';

class AppSettings extends ChangeNotifier {
  double _alarmVolume = 50;
  double _textSize = 20;
  String _language = 'English';
  Locale _locale = Locale('en');

  double get alarmVolume => _alarmVolume;
  double get textSize => _textSize;
  String get language => _language;
  Locale get locale => _locale;

  void setAlarmVolume(double value) {
    _alarmVolume = value;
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

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  TextEditingController _nameController = TextEditingController(text: 'John Doe');
  TextEditingController _ageController = TextEditingController(text: '70');
  TextEditingController _conditionController = TextEditingController();
  List<String> _conditions = ['Hypertension'];

  void _addCondition() {
    if (_conditionController.text.isNotEmpty) {
      setState(() {
        _conditions.add(_conditionController.text);
        _conditionController.clear();
      });
    }
  }

  void _removeCondition(String condition) {
    setState(() {
      _conditions.remove(condition);
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.translate('settings') ?? 'Settings', style: TextStyle(fontSize: 24)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage('assets/avatar.png'),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: localizations?.translate('name') ?? 'Name', border: OutlineInputBorder()),
              style: TextStyle(fontSize: settings.textSize),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _ageController,
              decoration: InputDecoration(labelText: localizations?.translate('age') ?? 'Age', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              style: TextStyle(fontSize: settings.textSize),
            ),
            SizedBox(height: 20),
            Text(localizations?.translate('conditions') ?? 'Conditions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _conditions.map((condition) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: Chip(
                      label: Text(condition, style: TextStyle(fontSize: settings.textSize)),
                      onDeleted: () => _removeCondition(condition),
                      backgroundColor: Colors.lightBlueAccent.shade100,
                    ),
                  );
                }).toList(),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _conditionController,
                    decoration: InputDecoration(labelText: localizations?.translate('add_condition') ?? 'Add Condition', border: OutlineInputBorder()),
                    style: TextStyle(fontSize: settings.textSize),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add, size: 30),
                  onPressed: _addCondition,
                ),
              ],
            ),
            Divider(height: 30, thickness: 2),
            Text(localizations?.translate('alarm_volume') ?? 'Alarm Volume', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Slider(
              value: settings.alarmVolume,
              min: 0,
              max: 100,
              divisions: 10,
              label: settings.alarmVolume.round().toString(),
              onChanged: (value) {
                settings.setAlarmVolume(value);
              },
            ),
            Text(localizations?.translate('text_size') ?? 'Text Size', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Slider(
              value: settings.textSize,
              min: 16,
              max: 30,
              divisions: 7,
              label: settings.textSize.round().toString(),
              onChanged: (value) {
                settings.setTextSize(value);
              },
            ),
            Text(localizations?.translate('language') ?? 'Language', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: settings.language,
              items: ['English', 'Thai'].map((String lang) {
                return DropdownMenuItem<String>(
                  value: lang,
                  child: Text(lang, style: TextStyle(fontSize: settings.textSize)),
                );
              }).toList(),
              onChanged: (value) {
                settings.setLanguage(value!);
              },
            ),
            Divider(height: 30, thickness: 2),
            Text(localizations?.translate('personal_doctor_contact') ?? 'Personal Doctor Contact', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24)),
              onPressed: () {
                Navigator.pushNamed(context, '/doctor_info');
              },
              child: Text(localizations?.translate('go_to_doctor_info') ?? 'Go to Doctor Info', style: TextStyle(fontSize: settings.textSize)),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24)),
              onPressed: () => Navigator.pop(context),
              child: Text(localizations?.translate('back_to_home') ?? 'Back to Home', style: TextStyle(fontSize: settings.textSize)),
            ),
          ],
        ),
      ),
    );
  }
}
