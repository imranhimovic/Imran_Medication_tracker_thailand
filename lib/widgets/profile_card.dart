import 'dart:io';

import 'package:flutter/material.dart';
import 'package:medicine_tracker/pages/settings/profile_page.dart';
import 'package:provider/provider.dart';
import '../app_settings.dart';

class ProfileCard extends StatelessWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;
  final String? profileImage;  // Nullable image path
  final Function(String, String, String?) onUpdate; // Update with image parameter

  const ProfileCard({
    required this.elderlyFirstName,
    required this.elderlyLastName,
    required this.elderlyId,
    this.profileImage, // Allow passing a null image
    required this.onUpdate, // Add required parameter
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
              elderlyFirstName: elderlyFirstName,
              elderlyLastName: elderlyLastName,
              elderlyId: elderlyId,
            ),
          ),
        );

        if (updatedProfile != null) {
          onUpdate(
            updatedProfile["Firstname"],
            updatedProfile["Lastname"],
            updatedProfile["ImageFile"], // Update image path as well
          ); // Update state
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
                  backgroundImage: profileImage != null
                      ? FileImage(File(profileImage!)) // Display uploaded image
                      : const AssetImage('assets/picture/default_picture.jpg') as ImageProvider,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        elderlyFirstName,
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4), // Adds some spacing between first and last name
                      Text(
                        elderlyLastName,
                        style: TextStyle(fontSize: 25),
                      ),
                    ],
                  )
              ),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}
