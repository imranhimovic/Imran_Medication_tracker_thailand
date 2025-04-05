// ✅ Full AddBloodSugarPage with time/day UI and PUT logic
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AddBloodSugarPage extends StatefulWidget {
  final int elderlyId;
  final bool usePut;

  const AddBloodSugarPage({
    super.key,
    required this.elderlyId,
    this.usePut = false,
  });

  @override
  State<AddBloodSugarPage> createState() => _AddBloodSugarPageState();
}

class _AddBloodSugarPageState extends State<AddBloodSugarPage> {
  List<TimeOfDay> times = [TimeOfDay.now()];
  List<String> amPmSelections = ['AM'];
  List<String> selectedDays = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  TextEditingController startDateController = TextEditingController();
  int? activityId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.usePut) fetchActivityId();
  }

  Future<void> fetchActivityId() async {
    setState(() => isLoading = true);
    final url = Uri.parse(
        'http://54.254.89.173/api/activity/elderly/${widget.elderlyId}');

    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List && data.isNotEmpty) {
          final sugarActivity = data.firstWhere(
            (a) => a['type'] == 'Blood Sugar Level',
            orElse: () => null,
          );
          if (sugarActivity != null) {
            setState(() => activityId = sugarActivity['activity_id']);
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch activityId: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _addTimeField() {
    setState(() {
      times.add(TimeOfDay.now());
      amPmSelections.add('AM');
    });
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

  String formatTimeTo24HourWithSeconds(TimeOfDay time, String amPm) {
    int hour = time.hour;
    if (amPm == 'AM' && hour == 12) hour = 0;
    if (amPm == 'PM' && hour < 12) hour += 12;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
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

  Future<void> _submitSchedule() async {
    if (activityId == null) return;

    List<Map<String, dynamic>> payload = [];
    for (int i = 0; i < times.length; i++) {
      String timeStr =
          formatTimeTo24HourWithSeconds(times[i], amPmSelections[i]);
      for (String day in selectedDays) {
        payload.add({
          "activity_id": activityId,
          "caretaker_id": null,
          "day": _mapShortDayToFull(day),
          "elderly_id": widget.elderlyId,
          "end_date": "0000-00-00",
          "medication_id": null,
          "quantity": null,
          "schedule_id": null,
          "start_date": startDateController.text,
          "time": timeStr,
          "type": "Blood Sugar Level"
        });
      }
    }

    final url = Uri.parse(
        'http://54.254.89.173/api/schedule/blood_sugar/$activityId/edit');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Schedule updated successfully.")));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: ${response.body}")));
    }
  }

  void _showCupertinoTimePicker(int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 250,
          child: Row(
            children: [
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: times[index].hour % 12 == 0
                        ? 11
                        : (times[index].hour % 12) - 1,
                  ),
                  itemExtent: 32,
                  onSelectedItemChanged: (selectedHour) {
                    int hour = (selectedHour + 1) % 12;
                    if (hour == 12) hour = 0;
                    setState(() {
                      times[index] =
                          TimeOfDay(hour: hour, minute: times[index].minute);
                    });
                  },
                  children: List.generate(
                      12,
                      (i) => Center(
                          child: Text((i + 1).toString().padLeft(2, '0')))),
                ),
              ),
              const Text(" : ", style: TextStyle(fontSize: 24)),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: times[index].minute ~/ 5,
                  ),
                  itemExtent: 32,
                  onSelectedItemChanged: (selectedMinuteIndex) {
                    int minute = selectedMinuteIndex * 5;
                    setState(() {
                      times[index] =
                          TimeOfDay(hour: times[index].hour, minute: minute);
                    });
                  },
                  children: List.generate(
                      12,
                      (i) => Center(
                          child: Text((i * 5).toString().padLeft(2, '0')))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Blood Sugar')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: startDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Start Date',
                      border: OutlineInputBorder(),
                    ),
                    onTap: _selectStartDate,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: daysOfWeek.map((day) {
                      final selected = selectedDays.contains(day);
                      return FilterChip(
                        label: Text(day),
                        selected: selected,
                        onSelected: (bool value) => _onDaySelected(day, value),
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
                              onTap: () => _showCupertinoTimePicker(i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 16),
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(times[i].format(context)),
                                    const Icon(Icons.access_time,
                                        color: Colors.grey),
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
                              onChanged: (String? newValue) {
                                setState(() => amPmSelections[i] = newValue!);
                              },
                              items: ['AM', 'PM'].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Center(child: Text(value)),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addTimeField,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Time Block'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submitSchedule,
                    child: const Text('Submit Schedule'),
                  ),
                ],
              ),
            ),
    );
  }
}
