import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class MedicationImagePicker extends StatefulWidget {
  final String? initialImagePath;
  final Function(String) onImagePicked;

  const MedicationImagePicker({
    super.key,
    this.initialImagePath,
    required this.onImagePicked,
  });

  @override
  State<MedicationImagePicker> createState() => _MedicationImagePickerState();
}

class _MedicationImagePickerState extends State<MedicationImagePicker> {
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _imagePath = widget.initialImagePath;
  }

  Future<void> _pickImage(ImageSource source) async {
    await _requestPermissions();

    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
      widget.onImagePicked(pickedFile.path);
    }
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.camera,
      Permission.storage,
      Permission.photos, // iOS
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
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_imagePath != null)
          Image.file(
            File(_imagePath!),
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          )
        else
          Container(
            width: double.infinity,
            height: 200,
            color: Colors.grey[300],
            child: const Center(
              child: Text('No image selected'),
            ),
          ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => _showImageSourceSelector(context),
          icon: const Icon(Icons.camera_alt),
          label: const Text('Add Image'),
        ),
      ],
    );
  }
}