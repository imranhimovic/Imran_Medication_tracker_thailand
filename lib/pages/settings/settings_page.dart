import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medicine_tracker/widgets/headings/heading1.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../login/login_page.dart';

class SettingsPage extends StatefulWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;

  const SettingsPage({
    super.key,
    required this.elderlyFirstName,
    required this.elderlyLastName,
    required this.elderlyId,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadImagePath();
  }

  Future<void> _loadImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _imagePath = prefs.getString('elderly_image_path');
    });
  }

  Future<void> _saveImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('elderly_image_path', path);
  }

  Future<void> _pickImage(ImageSource source) async {
    await _requestPermissions();

    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
      await _saveImagePath(pickedFile.path);
    }
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.camera,
      Permission.storage,
      Permission.photos, // for iOS
    ].request();
  }

  void _showImageSourceSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Select Image Source"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Gallery"),
              onTap: () async {
                Navigator.pop(context);
                await _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4B3425),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Image Card Styled
              Card(
                color: const Color(0xFFD7CCC8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: ClipOval(
                          child: _imagePath != null
                              ? Image.file(
                            File(_imagePath!),
                            width: 160,
                            height: 160,
                            fit: BoxFit.cover,
                          )
                              : Container(
                            width: 160,
                            height: 160,
                            color: Colors.grey[300],
                            child: const Icon(
                                Icons.person, size: 80, color: Colors.white70),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Heading1(text: '${widget
                                .elderlyFirstName} ${widget
                                .elderlyLastName}'),
                          ),

                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4B3425),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _showImageSourceSelector(context),
                          icon: const Icon(Icons.camera_alt,
                              color: Colors.white),
                          label: const Text(
                            'Add Image',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Logout Card
              Card(
                color: const Color(0xFFD7CCC8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ListTile(
                  onTap: () => _logout(context),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.center, // Center the content
                    children: [
                      const Icon(Icons.logout, color: Colors.black87), // Logout icon
                      const SizedBox(width: 8), // Space between icon and text
                      const Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold, // Optional for emphasis
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }}