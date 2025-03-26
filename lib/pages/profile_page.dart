import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/profile_form.dart';
import '../widgets/related_person_card.dart';
import 'package:medicine_tracker/services/shared_preference_service.dart';

class ProfilePage extends StatefulWidget {
  final bool isCaretaker;
  String name;
  String age;

  ProfilePage({
    super.key,
    required this.isCaretaker,
    required this.name,
    required this.age,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEditing = false;
  late TextEditingController nameController;
  late TextEditingController ageController;
  late String selectedGender;
  File? _imageFile;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    ageController = TextEditingController(text: widget.age);
    selectedGender = "Male";
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> relatedPersons = widget.isCaretaker
        ? [
      {"name": "John Doe", "age": "75"},
      {"name": "Jane Smith", "age": "80"}
    ]
        : [
      {"name": "Robert Johnson", "age": "60", "gender": "Male"},
      {"name": "Emily Davis", "age": "55", "gender": "Female"},
    ];

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileAvatar(),
            _buildPersonalInformation(relatedPersons),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.35,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: _imageFile == null
                ? const AssetImage('assets/profile_picture.jpg')
                : FileImage(_imageFile!) as ImageProvider,
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey[300],
            backgroundImage: _imageFile == null
                ? const AssetImage('assets/profile_picture.jpg')
                : FileImage(_imageFile!) as ImageProvider,
            child: const Icon(Icons.camera_alt, size: 50, color: Colors.white),
          ),
        ),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Take a Photo'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Widget _buildPersonalInformation(List<Map<String, String>> relatedPersons) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileForm(
            nameController: nameController,
            ageController: ageController,
            isEditing: isEditing,
            genderOptions: ["Female", "Male", "Others"],
            selectedGender: selectedGender,
            onGenderChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  selectedGender = newValue;
                });
              }
            },
            onEditingChanged: () {
              setState(() {
                isEditing = !isEditing;
              });
            },
          ),
          SizedBox(
            width: double.infinity,
            child: RelatedPersonCard(
              isCaretaker: widget.isCaretaker,
              relatedPersons: relatedPersons,
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () {
          Navigator.pop(context, {
            "name": nameController.text,
            "age": ageController.text,
          });
        },
      ),
      title: const Text("Profile Details"),
      actions: [
        IconButton(
          icon: Icon(isEditing ? Icons.check : Icons.edit),
          onPressed: () {
            setState(() {
              isEditing = !isEditing;
            });
            if (!isEditing) {
              final settingsService = SettingsService();
              settingsService.save('name', nameController.text);
              settingsService.save('age', ageController.text);
            }
          },
        ),
      ],
    );
  }
}
