import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'app_settings.dart';
import 'bloc/user_bloc.dart';
import 'services/api_service.dart';
import 'services/localization_service.dart';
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
      child: ChangeNotifierProvider(
        create: (context) => AppSettings(),
        child: MedicationTrackerApp(),
      ),
    ),
  );
}

class MedicationTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Medication Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: TextTheme(
          bodyLarge: TextStyle(fontSize: settings.textSize),
          bodyMedium: TextStyle(fontSize: settings.textSize),
          titleLarge: TextStyle(fontSize: settings.textSize + 2, fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            textStyle: MaterialStateProperty.all<TextStyle>(
              TextStyle(fontSize: settings.textSize),
            ),
          ),
        ),
      ),
      locale: settings.locale,
      supportedLocales: [Locale('en'), Locale('th')],
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginPage(),
        '/home': (context) => HomePage(),
        '/medication_log': (context) => MedicationLogPage(),
        '/reminders': (context) => reminders_page(),
        '/settings': (context) => SettingsPage(
            name: 'Alex Smith',
            age: '30',
            gender: 'Male',
            isCaretaker: false,
        ),
      },
    );
  }
}
