import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:medicine_tracker/pages/medication/add_medication_page2+3.dart';

import '../../services/database_helper.dart';
import '../../widgets/buttons/custom_buttons.dart';
import '../../widgets/custom_medication_form.dart';
import '../../widgets/options/custom_questions.dart';
import 'package:permission_handler/permission_handler.dart';


class AddMedicationPage1 extends StatefulWidget {
  final int elderlyId;

  const AddMedicationPage1({super.key, required this.elderlyId});

  @override
  State<AddMedicationPage1> createState() => _AddMedicationPage1State();
}

class _AddMedicationPage1State extends State<AddMedicationPage1> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController intakeInstructionsController =
  TextEditingController();
  final TextEditingController modeOfIntakeController = TextEditingController();

  String mealTiming = 'No_Requirement';
  String? _imagePath; // To store the selected image path
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Load the saved image path for the medication name (if it exists)
    _loadImagePath();
  }
  void _showImageSourceSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Select Image Source"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Camera"),
              onTap: () async {
                Navigator.pop(context); // Close modal
                await _pickImage(ImageSource.camera); // Use camera
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Gallery"),
              onTap: () async {
                Navigator.pop(context); // Close modal
                await _pickImage(ImageSource.gallery); // Use gallery
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    await requestPermissions(); // ✅ Ensure permissions granted

    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final imagePath = pickedFile.path;

      // Save to DB if name is filled
      if (nameController.text.isNotEmpty) {
        await MedicationDatabaseHelper().insertMedication(
          nameController.text,
          imagePath,
        );
      }

      setState(() {
        _imagePath = imagePath;
      });
    }
  }

  Future<void> requestPermissions() async {
    final cameraStatus = await Permission.camera.status;
    final storageStatus = await Permission.storage.status;

    if (!cameraStatus.isGranted || !storageStatus.isGranted) {
      await [
        Permission.camera,
        Permission.storage,
        Permission.photos, // iOS
      ].request();
    }
  }





  Future<void> _loadImagePath() async {
    // Load the image path for the entered medication name
    if (nameController.text.isNotEmpty) {
      final savedImagePath =
      await MedicationDatabaseHelper().getImagePath(nameController.text);

      setState(() {
        _imagePath = savedImagePath;
      });
    }
  }

  void _goToNextPage() async {
    if (_formKey.currentState!.validate()) {
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/medication/elderly/${widget.elderlyId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': nameController.text,
          'dosage': dosageController.text,
          'mealTiming': mealTiming,
          'mode_of_intake': modeOfIntakeController.text,
          'intake_instructions': intakeInstructionsController.text,
        }),
      );

      if (response.statusCode == 201) {
        final medicationData = jsonDecode(response.body);
        final medicationId = medicationData['medication_id'];

        // Save the image path in SQLite for the medication
        if (_imagePath != null) {
          await MedicationDatabaseHelper().insertMedication(
            nameController.text,
            _imagePath!,
          );
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Medication created, proceed to step 2')),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddMedicationPage23(
              elderlyId: widget.elderlyId,
              medicationId: medicationId,
              dosage: dosageController.text,
              mealTiming: mealTiming,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create medication')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''), // Empty title
        actions: [
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Add Medication Title
                const Text(
                  'Add Medicine',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextInputCard(
                  controller: nameController,
                  label: 'Medicine Name',
                  hint: 'Paracetamol',
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter medication name' : null,

                ),
                const SizedBox(height: 16),
                const Text(
                  'Form of Medicine',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                CustomMedicationFormCard(
                  formOptions: [
                    {
                      "label": "Tablet",
                      "imagePath": "assets/images/tablet.jpg",
                    },
                    {
                      "label": "Capsule",
                      "imagePath": "assets/images/capsule.jpg"
                    },
                    {
                      "label": "Syrup",
                      "imagePath": "assets/images/syrup.jpg",
                    },
                    {
                      "label": "Injection",
                      "imagePath": "assets/images/injection.jpg",
                    },
                    {
                      "label": "Drops",
                      "imagePath": "assets/images/drops.jpg",
                    },
                    {
                      "label": "Cream/Ointment",
                      "imagePath": "assets/images/ointment.jpg",
                    },
                    {
                      "label": "Inhaler",
                      "imagePath": "assets/images/inhaler.jpg",
                    },
                    {
                      "label": "Suppository",
                      "imagePath": "assets/images/suppository.jpg",
                    },
                    {
                      "label": "Patch",
                      "imagePath": "assets/images/patch.jpg",
                    }
                  ],
                  formController: modeOfIntakeController,
                  dosageController: dosageController,
                ),
                const SizedBox(height: 16),
                MealTimingSelector(
                  selectedOption: mealTiming,
                  onChanged: (val) => setState(() => mealTiming = val),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: intakeInstructionsController,
                  decoration: const InputDecoration(
                    labelText: 'Intake Instructions (Optional)',
                  ),
                ),
                const SizedBox(height: 16),

                // 🔹 Image Picker Section
                const Text(
                  'Medication Image (Optional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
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
                ElevatedButton(
                  onPressed: () => _showImageSourceSelector(context),
                  child: Text('Add Medication Image'),
                ),

                const SizedBox(height: 32),
                Align(
                  alignment: Alignment.bottomRight,
                  child: CustomPrimaryButton(
                    onPressed: _goToNextPage,
                    text: 'Next',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}