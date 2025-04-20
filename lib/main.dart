import 'package:flutter/material.dart';
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login/login_page.dart';
import 'pages/home/home_page.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:http/http.dart' as http;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// ✅ RouteObserver to notify when pages become active again
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await clearSharedPreferences();

  tz.initializeTimeZones();
  await ScheduleManager.init();

  runApp(MyApp());
}

Future<void> clearSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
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
      navigatorObservers: [routeObserver], // ✅ RouteObserver added here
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
      final autoLogUrl =
          'http://54.254.89.173:80/api/auto_log_missed_schedules/$elderlyId';
      try {
        final response = await http.get(Uri.parse(autoLogUrl));
        print('📡 Auto log response: ${response.statusCode}');
      } catch (e) {
        print('❌ Failed to auto-log missed schedules: $e');
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage(elderlyId: elderlyId)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
