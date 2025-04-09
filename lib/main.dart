import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login/login_page.dart';
import 'pages/home/home_page.dart';
import 'notifications/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding
      .ensureInitialized(); // Ensure Flutter is initialized before clearing SharedPreferences
  await clearSharedPreferences(); // Clear SharedPreferences before starting the app

  tz.initializeTimeZones(); // Initialize timezone (required for scheduled notifications)
  await NotificationService.init(); // Initialize NotificationService

  runApp(MyApp());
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
    return MaterialApp(
      title: 'Medication App',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Poppins'),
      home: SplashScreen(),
      navigatorKey: navigatorKey,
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
