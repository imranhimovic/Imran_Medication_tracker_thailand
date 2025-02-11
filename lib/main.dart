import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/user_bloc.dart';
import 'services/api_service.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/medicationlog_page.dart';
import 'pages/reminders_page.dart';
import 'pages/settings_page.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => UserBloc(ApiService())),
      ],
      child: MedicationTrackerApp(),
    ),
  );
}

class MedicationTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Medication Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/medication_log': (context) => MedicationLogPage(),
        '/reminders': (context) => reminders_page(),
        '/settings': (context) => SettingsPage(),
      },
    );
  }
}
