import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:medicine_tracker/widgets/custom_buttons.dart';

class AddActivityPage4 extends StatefulWidget {
  final int elderlyId;
  final int activityId;
  final List<Map<String, dynamic>> activitySchedule;

  const AddActivityPage4({
    super.key,
    required this.elderlyId,
    required this.activityId,
    required this.activitySchedule,
  });

  @override
  _AddActivityPage4State createState() => _AddActivityPage4State();
}

class _AddActivityPage4State extends State<AddActivityPage4> {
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
        ? null
        : formatDateToISO(endDateController.text);

    List<Map<String, dynamic>> activitySchedules = [];
    for (var schedule in widget.activitySchedule) {
      activitySchedules.add({
        'elderly_id': widget.elderlyId,
        'start_date': startDate,
        'end_date': endDate,
        'day': schedule['day'],
        'time': schedule['time'],
        'activity_id': widget.activityId,
      });
    }

    print("📦 Activity Schedule to send:");
    print(const JsonEncoder.withIndent('  ').convert(activitySchedules));

    try {
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/schedule/activity/${widget.activityId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(activitySchedules),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Activity schedules created successfully')),
        );
        Navigator.pop(context); // Navigate back to the previous page
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create activity schedule')),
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
      appBar: AppBar(title: const Text('Add Activity Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Start and End Date',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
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
                  Checkbox(
                    value: isEndDateNever,
                    onChanged: (value) {
                      setState(() {
                        isEndDateNever = value!;
                        if (isEndDateNever) endDateController.clear();
                      });
                    },
                  ),
                  const Text('Never (Leave End Date empty)'),
                ],
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton(
                  onPressed: _submitData,
                  child: const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}