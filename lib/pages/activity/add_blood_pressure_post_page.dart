import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddBloodPressurePostPage extends StatefulWidget {
  final int elderlyId;

  const AddBloodPressurePostPage({super.key, required this.elderlyId});

  @override
  State<AddBloodPressurePostPage> createState() =>
      _AddBloodPressurePostPageState();
}

class _AddBloodPressurePostPageState extends State<AddBloodPressurePostPage> {
  List<String> selectedDays = [];
  List<TimeOfDay> times = [];
  List<String> amPmSelections = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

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
      amPmSelections.add('AM');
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

  Future<void> _submitNewActivityAndSchedule() async {
    final activityUrl = Uri.parse(
        'http://54.254.89.173/api/activity/elderly/${widget.elderlyId}');
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      final activityResponse = await http.post(
        activityUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {"activity_type": "Blood Pressure", "caretaker_id": null}),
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

      List<Map<String, dynamic>> payload = [];
      for (int i = 0; i < times.length; i++) {
        String timeStr = _formatTime(times[i], amPmSelections[i]);
        for (String day in selectedDays) {
          final fullDay = _mapShortDayToFull(day);
          final entry = {
            "activity_id": activityId,
            "caretaker_id": null,
            "day": fullDay,
            "elderly_id": widget.elderlyId,
            "end_date": "0000-00-00",
            "medication_id": null,
            "quantity": null,
            "schedule_id": null,
            "start_date": currentDate,
            "time": timeStr,
            "type": "Blood Pressure"
          };
          payload.add(entry);
        }
      }

      final scheduleUrl = Uri.parse(
          'http://54.254.89.173/api/schedule/blood_pressure/$activityId');
      final scheduleResponse = await http.post(
        scheduleUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (scheduleResponse.statusCode == 200 ||
          scheduleResponse.statusCode == 201) {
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
      appBar: AppBar(title: const Text('Create Blood Pressure Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomDaySelector(
              options: daysOfWeek,
              selectedValues: selectedDays,
              onSelectionChanged: _onDaySelected,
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
                              const Icon(Icons.access_time, color: Colors.grey),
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
                  ],
                ),
              ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _addTimeBlock,
              icon: const Icon(Icons.add),
              label: const Text('Add Time Block'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitNewActivityAndSchedule,
                child: const Text('Submit Schedule'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomDaySelector extends StatelessWidget {
  final List<String> options;
  final List<String> selectedValues;
  final void Function(String, bool) onSelectionChanged;

  const CustomDaySelector({
    super.key,
    required this.options,
    required this.selectedValues,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((label) {
        final isSelected = selectedValues.contains(label);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onSelectionChanged(label, !isSelected),
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black54,
                      fontWeight: FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
