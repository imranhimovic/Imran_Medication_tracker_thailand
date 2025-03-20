import 'package:flutter/material.dart';
import 'package:medicine_tracker/pages/profile_page.dart';
import 'package:provider/provider.dart';
import '../app_settings.dart';

class ProfileCard extends StatelessWidget {
  final String name;
  final String age;
  final bool isCaretaker;
  final Function(String, String) onUpdate; // Callback function

  const ProfileCard({
    required this.name,
    required this.age,
    required this.isCaretaker,
    required this.onUpdate, // Add required parameter
  });

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    List<String> nameParts = name.split(" ");

    return GestureDetector(
      onTap: () async {
        final updatedProfile = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProfilePage(
              isCaretaker: isCaretaker,
              name: name,
              age: age,
            ),
          ),
        );

        if (updatedProfile != null) {
          onUpdate(updatedProfile["name"], updatedProfile["age"]); // Update state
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
                      nameParts[0],
                      style: TextStyle(
                        fontSize: settings.textSize * 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (nameParts.length > 1)
                      Text(
                        nameParts.sublist(1).join(" "),
                        style: TextStyle(
                          fontSize: settings.textSize * 1.2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          "Age: $age",
                          style: TextStyle(fontSize: settings.textSize * 0.9),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isCaretaker ? "Caretaker" : "Elderly",
                            style: TextStyle(
                              fontSize: settings.textSize * 0.9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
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
