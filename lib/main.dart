import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login/login_page.dart';
import 'pages/home/home_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login/login_page.dart';
import 'pages/home/home_page.dart';
import 'pages/settings/settings_page.dart';
import 'package:provider/provider.dart';
import 'package:medicine_tracker/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure Flutter is initialized before clearing SharedPreferences
  await clearSharedPreferences(); // Clear SharedPreferences before starting the app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppSettings()),
      ],
      child: MyApp(),
    ),
  );
}

// Function to clear SharedPreferences
Future<void> clearSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // Clear all stored data
  print('SharedPreferences cleared');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);

    return MaterialApp(
      title: 'Medication App',
      locale: settings.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('th'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SplashScreen(),
           
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final elderlyId = prefs.getInt('elderly_id');

    if (token != null && elderlyId != null) {
      // Navigate to Home Page if token exists
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage(elderlyId: elderlyId)),
      );
    } else {
      // Navigate to Login Page if no token && elderlyId
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
