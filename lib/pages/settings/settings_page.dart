import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/shared_preference_service.dart';
import 'profile_page.dart';
import 'package:medicine_tracker/services/localization_service.dart';
import 'package:medicine_tracker/widgets/profile_card.dart';
import 'package:medicine_tracker/widgets/font_size_card.dart';
import 'package:medicine_tracker/widgets/language_card.dart';
import 'package:medicine_tracker/app_settings.dart';

class SettingsPage extends StatefulWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;

  SettingsPage({
    required this.elderlyFirstName,
    required this.elderlyLastName,
    required this.elderlyId,
  });

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late String elderlyFirstName;
  late String elderlyLastName;
  late int elderlyId;
  late String? profileImage;

  @override
  void initState() {
    super.initState();
    elderlyFirstName = widget.elderlyFirstName;
    elderlyLastName = widget.elderlyLastName;
    elderlyId = widget.elderlyId;
    profileImage = null;  // Initially no image

    // Load the saved profile image path (if any)
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final settingsService = SettingsService();
    final imagePath = await settingsService.get<String>('ProfileImage');
    setState(() {
      profileImage = imagePath;
    });
  }

  void updateProfile(String newFirstName, String newLastName, String? newImage) {
    setState(() {
      elderlyFirstName = newFirstName;
      elderlyLastName = newLastName;
      profileImage = newImage; // Update image as well
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations?.translate('settings') ?? 'Settings',
          style: TextStyle(fontSize: settings.textSize),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ProfileCard(
              elderlyFirstName: elderlyFirstName,
              elderlyLastName: elderlyLastName,
              elderlyId: elderlyId,
              profileImage: profileImage, // Pass the profile image
              onUpdate: updateProfile, // Pass update function to ProfileCard
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FontSizeCard(),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: LanguageCard(),
            ),
          ],
        ),
      ),
    );
  }
}
