import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddMedicationPage extends StatefulWidget {
  final int elderlyId;

  const AddMedicationPage({super.key, required this.elderlyId});

  @override
  _AddMedicationPageState createState() => _AddMedicationPageState();
}

class _AddMedicationPageState extends State<AddMedicationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController modeController = TextEditingController();
  final TextEditingController intakeInstructionsController =
      TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  bool isLoading = false;

  // Function to add medication
  Future<void> addMedication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      // Add medication
      final medicationResponse = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/medication/elderly/${widget.elderlyId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': nameController.text,
          'dosage': dosageController.text,
          'mode_of_intake': modeController.text,
          'intake_instructions': intakeInstructionsController.text,
        }),
      );

      if (medicationResponse.statusCode == 201) {
        final medicationData = jsonDecode(medicationResponse.body);
        final medicationId = medicationData['medication_id'];

        // Add schedule for the medication
        final scheduleResponse = await http.post(
          Uri.parse(
              'http://54.254.89.173:80/api/schedule/medication/$medicationId'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'elderly_id': widget.elderlyId,
            'start_date': startDateController.text,
            'time': timeController.text,
            'day': 'Monday', // Example: You can make this dynamic
            'quantity': 1, // Example: You can make this dynamic
          }),
        );

        if (scheduleResponse.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Medicine added successfully!')),
          );

          // Navigate back to Home Page and refresh medications
          Navigator.pop(context, true); // Pass `true` to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add schedule')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add medication')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Medication')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration:
                            InputDecoration(labelText: 'Medication Name'),
                        validator: (value) => value!.isEmpty
                            ? 'Please enter medication name'
                            : null,
                      ),
                      TextFormField(
                        controller: dosageController,
                        decoration: InputDecoration(labelText: 'Dosage'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter dosage' : null,
                      ),
                      TextFormField(
                        controller: modeController,
                        decoration:
                            InputDecoration(labelText: 'Mode of Intake'),
                        validator: (value) => value!.isEmpty
                            ? 'Please enter mode of intake'
                            : null,
                      ),
                      TextFormField(
                        controller: intakeInstructionsController,
                        decoration: InputDecoration(
                            labelText: 'Intake Instructions (Optional)'),
                      ),
                      TextFormField(
                        controller: startDateController,
                        decoration: InputDecoration(
                            labelText: 'Start Date (YYYY-MM-DD)'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter start date' : null,
                      ),
                      TextFormField(
                        controller: timeController,
                        decoration:
                            InputDecoration(labelText: 'Time (HH:MM:SS)'),
                        validator: (value) =>
                            value!.isEmpty ? 'Please enter time' : null,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: addMedication,
                        child: Text('Add Medication'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
