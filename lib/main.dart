import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'medicationlog_page.dart';
import 'reminders_page.dart';
import 'settings_page.dart';

void main() {
  runApp(MedicationTrackerApp());
}

class MedicationTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Medication Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/login', // Start with the login page
      routes: {
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/medication_log': (context) => MedicationLogPage(),
        '/reminders': (context) => RemindersPage(),
        '/settings': (context) => SettingsPage(),
      },
    );
  }
}

//Navigation Flow
// Login Page → First screen
// Home Page → After successful login
// Medication Log Page → Logs of medicines taken
// Reminders Page → Setting up medication reminders
// Settings Page → General settings