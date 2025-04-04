import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/profile_form.dart';
import 'package:medicine_tracker/services/shared_preference_service.dart';

class ProfilePage extends StatefulWidget {
  final String elderlyFirstName;
  final String elderlyLastName;
  final int elderlyId;

  ProfilePage({
    required this.elderlyFirstName,
    required this.elderlyLastName,
    required this.elderlyId,
  });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEditing = false;
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  File? _imageFile;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    firstNameController = TextEditingController(text: widget.elderlyFirstName);
    lastNameController = TextEditingController(text: widget.elderlyLastName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileAvatar(),
            _buildPersonalInformation(),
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

  Widget _buildPersonalInformation() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileForm(
            firstNameController: firstNameController,
            lastNameController: lastNameController,
            isEditing: isEditing,
            onEditingChanged: () {
              setState(() {
                isEditing = !isEditing;
              });
            },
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
            "Firstname": firstNameController.text,
            "Lastname": lastNameController.text,
            "ImageFile": _imageFile?.path,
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
              settingsService.save('Firstname', firstNameController.text);
              settingsService.save('Lastname', lastNameController.text);
              // Save the image file path as well
              if (_imageFile != null) {
                settingsService.save('ProfileImage', _imageFile!.path);
              }
            }
          },
        ),
      ],
    );
  }
}
