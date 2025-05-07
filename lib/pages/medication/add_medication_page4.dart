import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:medicine_tracker/widgets/buttons/buttons.dart';
import 'package:medicine_tracker/widgets/buttons/custom_buttons.dart';
import 'package:medicine_tracker/widgets/headings/heading1.dart';

import '../home/home_page.dart';

class AddMedicationPage4 extends StatefulWidget {
  final int elderlyId;
  final int medicationId;
  final List<Map<String, dynamic>> medicationSchedule;
  final String mealTiming;

  const AddMedicationPage4({
    super.key,
    required this.elderlyId,
    required this.medicationId,
    required this.medicationSchedule,
    required this.mealTiming,
  });

  @override
  _AddMedicationPage4State createState() => _AddMedicationPage4State();
}

class _AddMedicationPage4State extends State<AddMedicationPage4> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  bool isEndDateNever = false;

  String formatDateToISO(String date) {
    try {
      final parsedDate = DateFormat('dd-MM-yyyy').parse(date);
      return DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(parsedDate);
    } catch (e) {
      print("❌ Error formatting date: $e");
      return date;
    }
  }

  String _convertDayToFull(String shortDay) {
    final mapping = {
      'SU': 'Sunday',
      'MO': 'Monday',
      'TU': 'Tuesday',
      'WE': 'Wednesday',
      'TH': 'Thursday',
      'FR': 'Friday',
      'SA': 'Saturday'
    };
    return mapping[shortDay] ?? shortDay;
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  Future<void> _submitData() async {
    String startDate = formatDateToISO(startDateController.text);
    String? endDate = isEndDateNever
        ? null // Use null instead of 'null'
        : formatDateToISO(endDateController.text);

    List<Map<String, dynamic>> medicationSchedules = [];
    for (var schedule in widget.medicationSchedule) {
      medicationSchedules.add({
        'elderly_id': widget.elderlyId,
        'start_date': startDate,
        'end_date': endDate,
        'day': _convertDayToFull(schedule['day']),
        'time': schedule['time'],
        'quantity': schedule['quantity'],
        'medication_id': widget.medicationId,
        'meal_timing': widget.mealTiming, // ✅ added
      });
    }
    print("✅ Submitting with medicationId: ${widget.medicationId}");

    print("📦 Medication Schedule to send:");
    print(const JsonEncoder.withIndent('  ').convert(medicationSchedules));

    try {
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/schedule/medication/${widget.medicationId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(medicationSchedules),
      );
      print("📦 Final payload:");
      print(const JsonEncoder.withIndent('  ').convert(medicationSchedules));

      if (response.statusCode == 201) {
        // Show a SnackBar for debugging
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medication schedules created successfully'),
          ),
        );

        // Show success modal
        showDialog(
          context: context,
          barrierDismissible: false, // Prevent dismissing by tapping outside
          builder: (BuildContext context) {
            Future.delayed(const Duration(seconds: 2), () {
              Navigator.of(context).pop(); // Close the dialog

              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => HomePage(elderlyId: widget.elderlyId),
                ),
                    (route) => false, // Remove all previous routes
              );
            });
            return AlertDialog(
              title: const Text('Success'),
              content: const Text('Medication schedules created successfully!'),
              actions: [
                Center(
                  child: CircularProgressIndicator(), // Optional loading indicator
                ),
              ],
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create medication schedule')),
        );
        print('❌ Server error response: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
      print('❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Heading1(text: 'Start and End Date')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: const Text(
                  'When does your medication start and end?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,

                  ),
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => _pickDate(startDateController),
                child: AbsorbPointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextFormField(
                      controller: startDateController,
                      decoration: const InputDecoration.collapsed(
                        hintText: 'Start Date (DD-MM-YYYY)',
                      ),
                      keyboardType: TextInputType.datetime,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _pickDate(endDateController),
                child: AbsorbPointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextFormField(
                      controller: endDateController,
                      decoration: const InputDecoration.collapsed(
                        hintText: 'End Date (DD-MM-YYYY) or "Never"',
                      ),
                      keyboardType: TextInputType.datetime,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  CustomCheckboxButton(
                    isSelected: isEndDateNever,
                    onTap: () {
                      setState(() {
                        isEndDateNever = !isEndDateNever;
                        if (isEndDateNever) endDateController.clear();
                      });
                    },
                    label: 'Never (Leave End Date empty)',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              StyledButton(text: 'Submit', onPressed: _submitData),

            ],
          ),
        ),
      ),
    );
  }
}
