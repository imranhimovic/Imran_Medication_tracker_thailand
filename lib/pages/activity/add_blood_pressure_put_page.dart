import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AddBloodPressurePutPage extends StatefulWidget {
  final int elderlyId;
  final int activityId;

  const AddBloodPressurePutPage({
    super.key,
    required this.elderlyId,
    required this.activityId,
  });

  @override
  State<AddBloodPressurePutPage> createState() =>
      _AddBloodPressurePutPageState();
}

class _AddBloodPressurePutPageState extends State<AddBloodPressurePutPage> {
  bool isLoading = true;
  List<String> selectedDays = [];
  List<TimeOfDay> times = [];
  List<String> amPmSelections = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
  }

  String _mapFullDayToShort(String fullDay) {
    const map = {
      'Sunday': 'SU',
      'Monday': 'MO',
      'Tuesday': 'TU',
      'Wednesday': 'WE',
      'Thursday': 'TH',
      'Friday': 'FR',
      'Saturday': 'SA',
    };
    return map[fullDay] ?? '';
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

  Future<void> _fetchSchedule() async {
    setState(() {
      times = [];
      amPmSelections = [];
      selectedDays = [];
    });

    final url = Uri.parse(
        'http://54.254.89.173/api/schedule/elderly/${widget.elderlyId}');
    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print("[GET] Schedule Data: $data");

        final filtered = (data as List)
            .where((entry) => entry['activity_id'] == widget.activityId)
            .map((entry) => entry as Map<String, dynamic>)
            .toList();

        final Set<String> daySet = {};
        final Set<String> seenTime = {};
        final List<TimeOfDay> extractedTimes = [];
        final List<String> extractedAmPm = [];

        for (var item in filtered) {
          final day = _mapFullDayToShort(item['day']);
          daySet.add(day);

          final time = item['time'] as String;
          if (seenTime.contains(time)) continue;
          seenTime.add(time);

          final timeParts = time.split(":");
          int hour = int.parse(timeParts[0]);
          int minute = int.parse(timeParts[1]);

          final isPM = hour >= 12;
          if (hour > 12) hour -= 12;
          if (hour == 0) hour = 12;

          extractedTimes.add(TimeOfDay(hour: hour, minute: minute));
          extractedAmPm.add(isPM ? 'PM' : 'AM');
        }

        setState(() {
          selectedDays = daySet.toList();
          times = extractedTimes;
          amPmSelections = extractedAmPm;
          isLoading = false;
        });
      } else {
        print("[GET] Failed: ${res.statusCode} ${res.body}");
      }
    } catch (e) {
      print('[ERROR] Fetch schedule failed: $e');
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

  Future<void> _submitUpdatedSchedule() async {
    final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    List<Map<String, dynamic>> payload = [];

    for (int i = 0; i < times.length; i++) {
      String timeStr = _formatTime(times[i], amPmSelections[i]);
      for (String day in selectedDays) {
        final fullDay = _mapShortDayToFull(day);
        final entry = {
          "activity_id": widget.activityId,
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
        print('[LOG] Adding: $entry');
      }
    }

    print("[PUT] Payload Length: ${payload.length}");
    final url = Uri.parse(
        'http://54.254.89.173/api/schedule/blood_pressure/${widget.activityId}/edit');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    print("[PUT] Status: ${response.statusCode}");
    print("[PUT] Response: ${response.body}");

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule updated successfully!')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Blood Pressure Schedule')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                          IconButton(
                            onPressed: () => _removeTimeBlock(i),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          )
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
                    onPressed: _submitUpdatedSchedule,
                    child: const Text('Update Schedule'),
                  ),
                ],
              ),
            ),
    );
  }
}
