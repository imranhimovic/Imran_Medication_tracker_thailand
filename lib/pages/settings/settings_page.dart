import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../login/login_page.dart';

class SettingsPage extends StatelessWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;

  const SettingsPage(
      {super.key,
      required this.elderlyFirstName,
      required this.elderlyLastName,
      required this.elderlyId});

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all stored session data

    // Navigate to the login page or entry point
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false, // Remove all previous routes
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings Page',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 8),
              Text(
                'Elderly Name:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                elderlyFirstName,
                style: TextStyle(fontSize: 16),
              ),
              Text(
                elderlyLastName,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 32),
              Text(
                'Settings Options:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.person),
                title: Text('Profile'),
                onTap: () {
                  // Navigate to Profile Page
                },
              ),
              ListTile(
                leading: Icon(Icons.notifications),
                title: Text('Notifications'),
                onTap: () {
                  // Navigate to Notifications Settings
                },
              ),
              ListTile(
                leading: Icon(Icons.logout),
                title: Text('Logout'),
                onTap: () {
                  logout(context);// Handle Logout
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
