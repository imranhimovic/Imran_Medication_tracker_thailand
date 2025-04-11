import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import '../../widgets/options/custom_questions.dart';
import '../../widgets/buttons/custom_buttons.dart';

class AddBloodSugarPutPage extends StatefulWidget {
  final int elderlyId;
  final int activityId;

  const AddBloodSugarPutPage(
      {super.key, required this.elderlyId, required this.activityId});

  @override
  State<AddBloodSugarPutPage> createState() => _AddBloodSugarPutPageState();
}

class _AddBloodSugarPutPageState extends State<AddBloodSugarPutPage> {
  List<TimeOfDay> selectedTimes = [];
  List<String> amPmSelections = [];
  List<String> selectedDays = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  bool isEndDateNever = false;

  @override
  void initState() {
    super.initState();
    fetchSchedule();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    DateTime initialDate = DateTime.now();
    if (controller.text.isNotEmpty) {
      try {
        initialDate = DateFormat('dd-MM-yyyy').parse(controller.text);
      } catch (_) {}
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  void _showCupertinoTimePicker(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTimes[index],
    );
    if (picked != null) {
      setState(() => selectedTimes[index] = picked);
    }
  }

  void _addTimeBlock() {
    setState(() {
      selectedTimes.add(TimeOfDay.now());
      amPmSelections.add(TimeOfDay.now().hour >= 12 ? 'PM' : 'AM');
    });
  }

  void _removeTimeBlock(int index) {
    setState(() {
      selectedTimes.removeAt(index);
      amPmSelections.removeAt(index);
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

  TimeOfDay _parseTime(String timeStr) {
    final format = DateFormat.Hms();
    final dateTime = format.parse(timeStr);
    return TimeOfDay.fromDateTime(dateTime);
  }

  Future<void> fetchSchedule() async {
    final response = await http.get(Uri.parse(
        'http://54.254.89.173/api/schedule/elderly/${widget.elderlyId}'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      print('[GET] Raw schedule response: $data');

      final List<dynamic> schedules = data
          .where((entry) =>
              entry['activity_id'] == widget.activityId &&
              entry['type'] == 'Blood Sugar Level')
          .toList();

      if (schedules.isEmpty) {
        print('[DEBUG] No schedules found for this activity');
        return;
      }

      final Set<String> daySet = {};
      final Set<String> timeSet = {};

      String? commonStartDate = schedules.first['start_date'];
      String? commonEndDate = schedules.first['end_date'];

      for (var schedule in schedules) {
        print('[DEBUG] Schedule entry: $schedule');
        daySet.add(schedule['day']);
        timeSet.add(schedule['time']);
      }

      String formattedStart = '';
      if (commonStartDate != null &&
          commonStartDate.isNotEmpty &&
          commonStartDate != '0000-00-00') {
        try {
          if (commonStartDate.contains('-')) {
            // Safely detect the format
            if (commonStartDate.split('-')[0].length == 4) {
              // It's already in yyyy-MM-dd
              final parsed = DateTime.parse(commonStartDate);
              formattedStart = DateFormat('dd-MM-yyyy').format(parsed);
            } else {
              // Assume it's already in dd-MM-yyyy
              formattedStart = commonStartDate;
            }
          }
        } catch (e) {
          print('[ERROR] Invalid start date from backend: $commonStartDate');
        }
      }

      String formattedEnd = '';
      if (commonEndDate != null &&
          commonEndDate.isNotEmpty &&
          commonEndDate != '0000-00-00') {
        try {
          if (commonEndDate.contains('-')) {
            if (commonEndDate.split('-')[0].length == 4) {
              final parsed = DateTime.parse(commonEndDate);
              formattedEnd = DateFormat('dd-MM-yyyy').format(parsed);
            } else {
              formattedEnd = commonEndDate;
            }
          }
        } catch (e) {
          print('[ERROR] Invalid end date from backend: $commonEndDate');
        }
      }

      setState(() {
        selectedDays = daySet.map(_mapFullDayToShort).toList();
        selectedTimes = timeSet.map((t) => _parseTime(t)).toList();
        amPmSelections =
            selectedTimes.map((t) => t.hour >= 12 ? 'PM' : 'AM').toList();
        startDateController.text = formattedStart;
        endDateController.text = formattedEnd;
      });
    } else {
      print('[ERROR] Failed to fetch schedule: ${response.statusCode}');
      print('[ERROR] Body: ${response.body}');
    }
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

  Future<void> submitSchedule() async {
    if (selectedDays.isEmpty ||
        selectedTimes.isEmpty ||
        startDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please complete all required fields.')));
      return;
    }

    await http.delete(
      Uri.parse(
          'http://54.254.89.173/api/schedule/blood_sugar/${widget.activityId}/edit'),
    );

    final startDateIso =
        DateFormat('dd-MM-yyyy').parse(startDateController.text);
    final formattedStartDate = DateFormat('yyyy-MM-dd').format(startDateIso);

    String? formattedEndDate;
    if (!isEndDateNever && endDateController.text.isNotEmpty) {
      final endDateIso = DateFormat('dd-MM-yyyy').parse(endDateController.text);
      formattedEndDate = DateFormat('yyyy-MM-dd').format(endDateIso);
    }

    final newSchedules = <Map<String, dynamic>>[];
    for (int i = 0; i < selectedTimes.length; i++) {
      print('[DEBUG] Selected time: ${selectedTimes[i]}');
      print('[DEBUG] AM/PM selection: ${amPmSelections[i]}');
      String timeStr = _formatTime(selectedTimes[i], amPmSelections[i]);
      for (String day in selectedDays) {
        final entry = {
          'activity_id': widget.activityId,
          'elderly_id': widget.elderlyId,
          'day': _mapShortDayToFull(day),
          'time': timeStr,
          'start_date': formattedStartDate,
          'end_date': formattedEndDate,
          'type': 'Blood Sugar Level',
          'medication_id': null,
          'quantity': null,
          'schedule_id': null,
        };
        print('[PAYLOAD] $entry');
        newSchedules.add(entry);
      }
    }

    print(
        '[PUT] Sending to: http://54.254.89.173/api/schedule/blood_sugar/${widget.activityId}/edit');
    print('[PUT] Payload: ${json.encode(newSchedules)}');

    final response = await http.put(
      Uri.parse(
          'http://54.254.89.173/api/schedule/blood_sugar/${widget.activityId}/edit'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(newSchedules),
    );

    print('[PUT] Status Code: ${response.statusCode}');
    print('[PUT] Response Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScheduleManager.deleteSchedulesByMedicationName("Blood Sugar Level");
      for (var schedule in jsonDecode(response.body)['schedules']) {
        final timeStr = schedule['time'] ?? '00:00:00';
        final dayStr = schedule['day'] ?? 'Monday';
        ScheduleManager.scheduleMedication(schedule["schedule_id"].toString(),
            "Blood Sugar Level", timeStr, dayStr, endDate: formattedEndDate);
      }
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to update schedules.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Blood Sugar Level')),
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
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < selectedTimes.length; i++)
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
                                  selectedTimes[i].format(context),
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
                  onPressed: submitSchedule,
                  text: 'Save Changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
