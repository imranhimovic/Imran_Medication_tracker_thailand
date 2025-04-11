import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import '../../widgets/options/custom_questions.dart';
import '../../widgets/buttons/custom_buttons.dart';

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

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  bool isEndDateNever = false;

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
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

          if (startDateController.text.isEmpty && item['start_date'] != null) {
            final parsed = DateTime.tryParse(item['start_date']);
            if (parsed != null) {
              startDateController.text =
                  DateFormat('dd-MM-yyyy').format(parsed);
            }
          }

          if (endDateController.text.isEmpty &&
              item['end_date'] != null &&
              item['end_date'] != "0000-00-00") {
            final parsed = DateTime.tryParse(item['end_date']);
            if (parsed != null) {
              endDateController.text = DateFormat('dd-MM-yyyy').format(parsed);
            }
          }
        }

        setState(() {
          selectedDays = daySet.toList();
          times = extractedTimes;
          amPmSelections = extractedAmPm;
          isLoading = false;
        });
      }
    } catch (e) {
      print('[ERROR] Fetch schedule failed: \$e');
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

  Future<void> _submitUpdatedSchedule() async {
    final startDateIso =
        DateFormat('dd-MM-yyyy').parse(startDateController.text);
    final formattedStartDate = DateFormat('yyyy-MM-dd').format(startDateIso);

    String? formattedEndDate;
    if (!isEndDateNever && endDateController.text.isNotEmpty) {
      final endDateIso = DateFormat('dd-MM-yyyy').parse(endDateController.text);
      formattedEndDate = DateFormat('yyyy-MM-dd').format(endDateIso);
    }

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
          "end_date": formattedEndDate,
          "medication_id": null,
          "quantity": null,
          "schedule_id": null,
          "start_date": formattedStartDate,
          "time": timeStr,
          "type": "Blood Pressure"
        };
        payload.add(entry);
      }
    }

    final url = Uri.parse(
        'http://54.254.89.173/api/schedule/blood_pressure/${widget.activityId}/edit');
    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      ScheduleManager.deleteSchedulesByMedicationName("Blood Pressure");
      for (var schedule in jsonDecode(response.body)['schedules']) {
        final timeStr = schedule['time'] ?? '00:00:00';
        final dayStr = schedule['day'] ?? 'Monday';
        ScheduleManager.scheduleMedication(schedule["schedule_id"].toString(),
            "Blood Pressure", timeStr, dayStr, endDate: formattedEndDate);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule updated successfully!')),
      );
      Navigator.of(context)
          .pop(true); // return `true` to indicate update was successful
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: \${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Blood Pressure Schedule',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    for (int i = 0; i < times.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Row(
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
                                  height: 56,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 20),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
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
                                  items: ['AM', 'PM']
                                      .map((value) => DropdownMenuItem(
                                            value: value,
                                            child: Center(child: Text(value)),
                                          ))
                                      .toList(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (times.length > 1)
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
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
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9-]')),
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
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9-]')),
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
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: CustomPrimaryButton(
                        onPressed: _submitUpdatedSchedule,
                        text: 'Update Schedule',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
