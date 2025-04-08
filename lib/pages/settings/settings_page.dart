import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;

  const SettingsPage(
      {super.key,
      required this.elderlyFirstName,
      required this.elderlyLastName,
      required this.elderlyId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                // Handle Logout
              },
            ),
          ],
        ),
      ),
    );
  }
}
