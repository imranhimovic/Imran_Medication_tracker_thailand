import 'package:flutter/material.dart';
import 'package:medicine_tracker/pages/profile_page.dart';
import 'package:provider/provider.dart';
import '../app_settings.dart';

class ProfileCard extends StatelessWidget {
  final String name;
  final String age;
  final String gender;
  final bool isCaretaker;

  const ProfileCard({
    required this.name,
    required this.age,
    required this.gender,
    required this.isCaretaker,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);

    return GestureDetector(
      onTap: () async {
        final updatedProfile = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfilePage(
              isCaretaker: isCaretaker,
              name: name,
              age: age,
              gender: gender,
            ),
          ),
        );

        if (updatedProfile != null) {
          // Update profile data
        }
      },
      child: Card(
        color: Colors.grey[350],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey[400]!, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.person, size: 40),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(fontSize: settings.textSize, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Age: $age  |  Gender: $gender",
                      style: TextStyle(fontSize: settings.textSize * 0.8),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isCaretaker ? "Caretaker" : "Elderly",
                        style: TextStyle(fontSize: settings.textSize * 0.8, fontWeight: FontWeight.bold),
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
    );
  }
}
