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
  List<TimeOfDay> times = [TimeOfDay.now()];
  List<String> amPmSelections = ['AM'];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  void _addTimeBlock() {
    setState(() {
      times.add(TimeOfDay.now());
      amPmSelections.add('AM');
    });
  }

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

  Future<void> _submitNewActivity() async {
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    List<Map<String, dynamic>> payload = [];

    for (int i = 0; i < times.length; i++) {
      String timeStr = _formatTime(times[i], amPmSelections[i]);
      for (String day in selectedDays) {
        payload.add({
          "activity_id": null,
          "caretaker_id": null,
          "day": _mapShortDayToFull(day),
          "elderly_id": widget.elderlyId,
          "end_date": "0000-00-00",
          "medication_id": null,
          "quantity": null,
          "schedule_id": null,
          "start_date": currentDate,
          "time": timeStr,
          "type": "Blood Pressure"
        });
      }
    }

    print("[POST] Payload: $payload");

    final url = Uri.parse('http://54.254.89.173/api/schedule/blood_pressure');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    print("[POST] Status: ${response.statusCode}");
    print("[POST] Response: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule created successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${response.body}')),
      );
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Blood Pressure Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: daysOfWeek.map((day) {
                final selected = selectedDays.contains(day);
                return FilterChip(
                  label: Text(day),
                  selected: selected,
                  onSelected: (val) => _onDaySelected(day, val),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              itemCount: times.length,
              itemBuilder: (context, i) {
                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () async {
                          TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: times[i],
                          );
                          if (picked != null) {
                            setState(() => times[i] = picked);
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(times[i].format(context)),
                              const Icon(Icons.access_time),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: DropdownButton<String>(
                        value: amPmSelections[i],
                        onChanged: (newVal) {
                          setState(() => amPmSelections[i] = newVal!);
                        },
                        items: ['AM', 'PM']
                            .map((value) => DropdownMenuItem(
                                  value: value,
                                  child: Center(child: Text(value)),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _addTimeBlock,
              icon: const Icon(Icons.add),
              label: const Text('Add Time Block'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitNewActivity,
              child: const Text('Submit Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}
