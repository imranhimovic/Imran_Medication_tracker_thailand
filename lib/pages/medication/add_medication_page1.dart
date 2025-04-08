import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:medicine_tracker/pages/medication/add_medication_page2+3.dart';
import 'package:medicine_tracker/widgets/custom_questions.dart'; // ✅ Correct
import 'package:medicine_tracker/widgets/custom_buttons.dart';

import '../../widgets/custom_medication_form.dart';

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
              medicationName: nameController.text,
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
                SizedBox(height: 16),
                Text(
                  'Form of Medicine',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 8),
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
                    // Add more forms here if needed
                  ],
                  formController: modeOfIntakeController,
                  dosageController: dosageController,
                ),
                SizedBox(height: 16),
                MealTimingSelector(
                  selectedOption: mealTiming,
                  onChanged: (val) => setState(() => mealTiming = val),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: intakeInstructionsController,
                  decoration: InputDecoration(
                    labelText: 'Intake Instructions (Optional)',
                  ),
                ),
                SizedBox(height: 32),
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
