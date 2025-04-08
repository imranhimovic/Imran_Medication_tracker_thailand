import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import 'package:medicine_tracker/widgets/custom_buttons.dart';

class AddMedicationPage4 extends StatefulWidget {
  final int elderlyId;
  final int medicationId;
  final List<Map<String, dynamic>> medicationSchedule;
  final String mealTiming;
  final String medicationName;

  const AddMedicationPage4({
    super.key,
    required this.elderlyId,
    required this.medicationId,
    required this.medicationSchedule,
    required this.mealTiming,
    required this.medicationName,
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
    String? endDate =
        isEndDateNever ? null : formatDateToISO(endDateController.text);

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

    print("📦 Medication Schedule to send:");
    print(const JsonEncoder.withIndent('  ').convert(medicationSchedules));

    try {
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/schedule/medication/${widget.medicationId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(medicationSchedules),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Medication schedules created successfully')),
        );

        for (var schedule in jsonDecode(response.body)['schedules']) {
          final timeStr = schedule['time'] ?? '00:00:00';
          final dayStr = schedule['day'] ?? 'Monday';
          final parts = timeStr.split(':'); // HH:mm:ss
          final now = DateTime.now();
          DateTime scheduledTime = DateTime(
            now.year,
            now.month,
            now.day,
            int.parse(parts[0]),
            int.parse(parts[1]),
          );

          final targetWeekday = ScheduleManager.getWeekdayNumber(dayStr);

          if (scheduledTime.weekday != targetWeekday ||
              scheduledTime.isBefore(now)) {
            // Move to the next occurrence of targetWeekday
            int daysUntilTarget = (targetWeekday - scheduledTime.weekday) % 7;
            if (daysUntilTarget == 0) {
              daysUntilTarget =
                  7; // today has already passed, so jump to next week
            }
            scheduledTime = scheduledTime.add(Duration(days: daysUntilTarget));
          }

          final key = "$dayStr ${parts[0]}:${parts[1]}";

          print("Scheduling medication for $key at $scheduledTime");

          ScheduleManager.scheduleMedication(
            scheduleId: schedule['schedule_id'].toString(),
            time: scheduledTime,
            medName: widget.medicationName,
            mapKey: key,
            endDate: endDate,
          );

// ✅ This is what returns to HomePage
          Navigator.of(context).popUntil((route) => route.isFirst);
        }

        // Return true to the previous screen
        Navigator.pop(context, true);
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
      appBar: AppBar(title: const Text('')),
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
              Align(
                alignment: Alignment.bottomRight,
                child: CustomPrimaryButton(
                  onPressed: _submitData,
                  text: 'Submit',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
