import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:medicine_tracker/pages/medication/add_medication_page2+3.dart';
import 'package:medicine_tracker/widgets/buttons/buttons.dart';
import 'package:medicine_tracker/widgets/headings/heading2.dart';

import '../../services/database_helper.dart';
import '../../widgets/add_image/medication_image_picker.dart';
import '../../widgets/buttons/custom_buttons.dart';
import '../../widgets/options/custom_medication_form.dart';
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
  final TextEditingController intakeInstructionsController = TextEditingController();
  final TextEditingController modeOfIntakeController = TextEditingController();

  String mealTiming = 'No_Requirement';
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();


  @override
  void initState() {
    super.initState();
    // _loadImagePath(); // Commented: nameController is empty initially
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    intakeInstructionsController.dispose();
    modeOfIntakeController.dispose();
    super.dispose();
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
                Navigator.pop(context);
                await _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text("Gallery"),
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

  Future<void> _pickImage(ImageSource source) async {
    await requestPermissions();

    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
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
        Permission.photos,
      ].request();
    }
  }

  Future<void> _loadImagePath() async {
    if (nameController.text.isNotEmpty) {
      final savedImagePath = await MedicationDatabaseHelper().getImagePath(nameController.text);
      setState(() {
        _imagePath = savedImagePath;
      });
    }
  }

  void _goToNextPage() async {
    if (_formKey.currentState!.validate()) {
      final response = await http.post(
        Uri.parse('http://54.254.89.173:80/api/medication/elderly/${widget.elderlyId}'),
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

        // Save the image path to SQLite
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
        title: const Heading2( text: 'Add Medicine',),
        actions: [
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: ElevatedButton(
                      onPressed: () => _showImageSourceSelector(context),
                      style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        elevation: 4,
                        backgroundColor: Colors.grey[200],
                      ),
                      child: _imagePath == null
                          ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey)
                          : ClipOval(
                        child: Image.file(
                          File(_imagePath!),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),


                CustomTextInputCard(
                  controller: nameController,
                  label: 'Medicine Name',
                  hint: 'Paracetamol',
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter medication name' : null,
                ),




                const SizedBox(height: 8),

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
                    {"label": "Tablet", "imagePath": "assets/images/tablet.png"},
                    {"label": "Capsule", "imagePath": "assets/images/capsule.png"},
                    {"label": "Syrup", "imagePath": "assets/images/syrup.png"},
                    {"label": "Injection", "imagePath": "assets/images/injection.png"},
                    {"label": "Drops", "imagePath": "assets/images/drops.png"},
                    {"label": "Cream/Ointment", "imagePath": "assets/images/ointment.png"},
                    {"label": "Inhaler", "imagePath": "assets/images/inhaler.png"},
                    {"label": "Suppository", "imagePath": "assets/images/suppository.png"},
                    {"label": "Patch", "imagePath": "assets/images/patch.png"},
                    {"label": "Others", "imagePath": "assets/images/patch.png"},
                  ],
                  formController: modeOfIntakeController,
                  dosageController: dosageController,
                ),

                const SizedBox(height: 8),

                MealTimingSelector(
                  selectedOption: mealTiming,
                  onChanged: (val) => setState(() => mealTiming = val),
                ),

                const SizedBox(height: 4),

                TextFormField(
                  controller: intakeInstructionsController,
                  decoration: const InputDecoration(
                    labelText: 'Intake Instructions (Optional)',
                  ),
                ),

                const SizedBox(height: 4),

                Center(child: StyledButton(text: 'Next', onPressed: _goToNextPage ))


              ],
            ),
          ),
        ),
      ),
    );
  }
}