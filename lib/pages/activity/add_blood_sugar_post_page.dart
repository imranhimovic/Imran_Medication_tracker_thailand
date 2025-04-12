import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import 'dart:convert';
import '../../widgets/options/custom_questions.dart';
import '../../widgets/buttons/custom_buttons.dart';
import 'package:flutter/services.dart';

class AddBloodSugarPostPage extends StatefulWidget {
  final int elderlyId;

  const AddBloodSugarPostPage({super.key, required this.elderlyId});

  @override
  State<AddBloodSugarPostPage> createState() => _AddBloodSugarPostPageState();
}

class _AddBloodSugarPostPageState extends State<AddBloodSugarPostPage> {
  List<String> selectedDays = [];
  List<TimeOfDay> times = [TimeOfDay.now()];
  List<String> amPmSelections = [TimeOfDay.now().hour >= 12 ? 'PM' : 'AM'];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  bool isEndDateNever = false;

  String _mapShortDayToFull(String shortDay) {
    const map = {
      'SU': 'Sunday',
      'MO': 'Monday',
      'TU': 'Tuesday',
      'WE': 'Wednesday',
      'TH': 'Thursday',
      'FR': 'Friday',
      'SA': 'Saturday',
    };
    return map[shortDay] ?? '';
  }

  String _formatTime(TimeOfDay time, String amPm) {
    int hour = time.hour;
    if (amPm == 'AM' && hour == 12) hour = 0;
    if (amPm == 'PM' && hour < 12) hour += 12;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
  }

  void _onDaySelected(String day, bool selected) {
    setState(() {
      if (selected) {
        selectedDays.add(day);
      } else {
        selectedDays.remove(day);
      }
    });
  }

  void _addTimeBlock() {
    setState(() {
      times.add(TimeOfDay.now());
      amPmSelections.add(TimeOfDay.now().hour >= 12 ? 'PM' : 'AM');
    });
  }

  void _removeTimeBlock(int index) {
    setState(() {
      times.removeAt(index);
      amPmSelections.removeAt(index);
    });
  }

  void _showCupertinoTimePicker(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: times[index],
    );
    if (picked != null) {
      setState(() => times[index] = picked);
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

  Future<void> _submitNewActivityAndSchedule() async {
    final activityUrl = Uri.parse(
        'http://54.254.89.173/api/activity/elderly/${widget.elderlyId}');

    try {
      final activityResponse = await http.post(
        activityUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {"activity_type": "Blood Sugar Level", "caretaker_id": null}),
      );

      if (activityResponse.statusCode != 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to create activity: ${activityResponse.body}')),
        );
        return;
      }

      final activityData = jsonDecode(activityResponse.body);
      final int activityId = activityData['activity_id'];

      final startDateIso =
          DateFormat('dd-MM-yyyy').parse(startDateController.text);
      final formattedStartDate = DateFormat('yyyy-MM-dd').format(startDateIso);

      String? formattedEndDate;
      if (!isEndDateNever && endDateController.text.isNotEmpty) {
        final endDateIso =
            DateFormat('dd-MM-yyyy').parse(endDateController.text);
        formattedEndDate = DateFormat('yyyy-MM-dd').format(endDateIso);
      }

      List<Map<String, dynamic>> payload = [];
      print('[DEBUG] Submitting schedule...');
      print('  Start Date: ${startDateController.text}');
      print('  End Date: ${endDateController.text}');
      print('  Selected Days: $selectedDays');
      for (int i = 0; i < times.length; i++) {
        print(
            '  Time ${i + 1}: ${times[i].format(context)} ${amPmSelections[i]}');
        String timeStr = _formatTime(times[i], amPmSelections[i]);
        for (String day in selectedDays) {
          final fullDay = _mapShortDayToFull(day);
          final entry = {
            "activity_id": activityId,
            "caretaker_id": null,
            "day": fullDay,
            "elderly_id": widget.elderlyId,
            "end_date": formattedEndDate,
            "medication_id": null,
            "quantity": null,
            "schedule_id": null,
            "start_date": formattedStartDate,
            "time": timeStr,
            "type": "Blood Sugar Level"
          };
          payload.add(entry);
        }
      }

      final scheduleUrl = Uri.parse(
          'http://54.254.89.173/api/schedule/blood_sugar/$activityId');
      final scheduleResponse = await http.post(
        scheduleUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (scheduleResponse.statusCode == 200 ||
          scheduleResponse.statusCode == 201) {
        for (var schedule in jsonDecode(scheduleResponse.body)['schedules']) {
          final timeStr = schedule['time'] ?? '00:00:00';
          final dayStr = schedule['day'] ?? 'Monday';
          ScheduleManager.scheduleMedication(schedule["schedule_id"].toString(),
              "Blood Sugar Level", timeStr, dayStr, endDate:  formattedEndDate);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule created successfully!')),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to create schedule: ${scheduleResponse.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Blood Sugar Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Blood Sugar Schedule',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              const Text(
                'Time',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < times.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: () => _showCupertinoTimePicker(i),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 20),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  times[i].format(context),
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const Icon(Icons.access_time,
                                    color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: DropdownButton<String>(
                            value: amPmSelections[i],
                            isExpanded: true,
                            underline: const SizedBox(),
                            onChanged: (String? newValue) {
                              setState(() {
                                amPmSelections[i] = newValue!;
                              });
                            },
                            items: <String>['AM', 'PM']
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Center(child: Text(value)),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (times.length > 1)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeTimeBlock(i),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              CustomPrimaryButton(
                onPressed: _addTimeBlock,
                text: 'Add Time Block',
              ),
              const SizedBox(height: 24),
              CustomDaySelector(
                options: daysOfWeek,
                selectedValues: selectedDays,
                onSelectionChanged: _onDaySelected,
              ),
              const SizedBox(height: 24),
              const Text(
                'Start and End Date',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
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
                        hintText:
                            'End Date (DD-MM-YYYY) or leave blank for "Never"',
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
              SizedBox(
                width: double.infinity,
                height: 48,
                child: CustomPrimaryButton(
                  onPressed: _submitNewActivityAndSchedule,
                  text: 'Submit Schedule',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
