import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // for setEquals()

class EditMedicationPage extends StatefulWidget {
  final int elderlyId;
  final Map<String, dynamic> medicationData;

  const EditMedicationPage({
    super.key,
    required this.elderlyId,
    required this.medicationData,
  });

  @override
  State<EditMedicationPage> createState() => _EditMedicationPageState();
}

class _EditMedicationPageState extends State<EditMedicationPage> {
  late final int medicationId;
  List<ScheduleBlockData> scheduleBlocks = [];

  Set<String> selectedDays = {};
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];
  final nameController = TextEditingController();
  final dosageController = TextEditingController();
  final modeController = TextEditingController();
  final mealTimingController = TextEditingController();
  final quantityController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  bool neverEnds = false;
  Set<String> allSelectedDays = {};

  // Original values for comparison
  late String originalName;
  late String originalDosage;
  late String originalMode;
  late String originalMealTiming;
  late String originalStartDate;
  late String originalEndDate;
  late String originalQuantity;

  @override
  void initState() {
    super.initState();

    medicationId = widget.medicationData['medication_id'];
    originalName = widget.medicationData['name'] ?? '';
    originalDosage = widget.medicationData['dosage'] ?? '';
    originalMode = widget.medicationData['mode_of_intake'] ?? '';
    originalMealTiming = widget.medicationData['mealTiming'] ?? '';

    nameController.text = originalName;
    dosageController.text = originalDosage;
    modeController.text = originalMode;
    mealTimingController.text = originalMealTiming;

    fetchSchedulesForMedication();
  }

  Future<void> fetchSchedulesForMedication() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return;

    final res = await http.get(
      Uri.parse(
          'http://54.254.89.173:80/api/schedule/elderly/${widget.elderlyId}/medication/$medicationId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200) {
      final List<dynamic> schedules = json.decode(res.body);
      final relevant =
          schedules.where((s) => s['medication_id'] == medicationId).toList();

      final Map<String, ScheduleBlockData> groupedByTime = {};

      for (var s in relevant) {
        final time = s['time']?.substring(0, 5);
        final dayShort = s['day']?.substring(0, 2).toUpperCase();

        if (time == null || dayShort == null || dayShort.isEmpty) continue;

        if (!groupedByTime.containsKey(time)) {
          groupedByTime[time] = ScheduleBlockData.fromJson(s);
        }

        groupedByTime[time]!.selectedDays.add(dayShort);
        groupedByTime[time]!.originalSelectedDays.add(dayShort);

        selectedDays.add(dayShort); // ✅ global top-of-page day chips
      }

      if (relevant.isNotEmpty) {
        final first = relevant.first;
        quantityController.text = first['quantity'].toString();
        originalQuantity = quantityController.text;

        if (first['start_date'] != null) {
          final start = DateFormat('yyyy-MM-dd').parse(first['start_date']);
          originalStartDate = DateFormat('dd-MM-yyyy').format(start);
          startDateController.text = originalStartDate;
        }

        if (first['end_date'] == null || first['end_date'].toString().isEmpty) {
          neverEnds = true;
          originalEndDate = '';
        } else {
          final end = DateFormat('yyyy-MM-dd').parse(first['end_date']);
          originalEndDate = DateFormat('dd-MM-yyyy').format(end);
          endDateController.text = originalEndDate;
        }
      }

      setState(() {
        scheduleBlocks = groupedByTime.values.toList();
      });
    }
  }

  bool isMedicationChanged() {
    return nameController.text != originalName ||
        dosageController.text != originalDosage ||
        modeController.text != originalMode ||
        mealTimingController.text != originalMealTiming;
  }

  bool isScheduleChanged() {
    final quantity = quantityController.text;
    final start = startDateController.text;
    final end = endDateController.text;

    // Check if any base values changed
    bool metaChanged = quantity != originalQuantity ||
        start != originalStartDate ||
        end != originalEndDate;

    // Check if time has changed in any block
    bool timeChanged = scheduleBlocks.any((block) {
      return block.time != block.originalTime;
    });

    // Check if day selection changed (global vs original union)
    final originalUnionDays = <String>{};
    for (final block in scheduleBlocks) {
      originalUnionDays.addAll(block.originalSelectedDays);
    }
    bool dayChanged = !setEquals(originalUnionDays, selectedDays);

    return metaChanged || timeChanged || dayChanged;
  }

  Future<void> submitMedicationChanges() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) {
      print('❌ No auth token found');
      return;
    }

    final body = {
      'name': nameController.text,
      'dosage': dosageController.text,
      'mode_of_intake': modeController.text,
      'intake_instructions': "",
      'mealTiming': mealTimingController.text,
    };

    print('📤 Sending PUT request to update medication details...');
    print('📦 Payload: ${json.encode(body)}');

    final res = await http.put(
      Uri.parse('http://54.254.89.173:80/api/medication/$medicationId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(body),
    );

    print('🔧 Response status: ${res.statusCode}');
    print('📨 Response body: ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('Failed to update medication');
    }
  }

  Future<void> submitScheduleUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return;

    final quantity = int.tryParse(quantityController.text) ?? 1;
    final start = DateFormat('dd-MM-yyyy').parse(startDateController.text);
    final end = (neverEnds || endDateController.text.isEmpty)
        ? null
        : DateFormat('dd-MM-yyyy').parse(endDateController.text);

    List<Map<String, dynamic>> updatedSchedules = [];

    for (final block in scheduleBlocks) {
      for (final dayAbbr in selectedDays) {
        final dayFull = {
          'SU': 'Sunday',
          'MO': 'Monday',
          'TU': 'Tuesday',
          'WE': 'Wednesday',
          'TH': 'Thursday',
          'FR': 'Friday',
          'SA': 'Saturday',
        }[dayAbbr]!;

        updatedSchedules.add({
          'schedule_id': block.scheduleId,
          'elderly_id': widget.elderlyId,
          'medication_id': medicationId,
          'start_date': DateFormat('yyyy-MM-dd').format(start),
          'end_date': end != null ? DateFormat('yyyy-MM-dd').format(end) : null,
          'day': dayFull,
          'time':
              '${block.time.hour.toString().padLeft(2, '0')}:${block.time.minute.toString().padLeft(2, '0')}:00',
          'quantity': quantity,
          'type': 'Medication',
          'activity_id': null,
          'caretaker_id': null,
        });
      }
    }

    print('📤 Sending updated schedules:');
    print(const JsonEncoder.withIndent('  ').convert(updatedSchedules));

    final res = await http.put(
      Uri.parse(
          'http://54.254.89.173:80/api/schedule/medication/$medicationId/edit'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(updatedSchedules),
    );

    print('🔧 Response status: ${res.statusCode}');
    print('📨 Response body: ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('Failed to update medication schedules');
    }
  }

  void addScheduleBlock() {
    setState(() {
      scheduleBlocks.add(ScheduleBlockData(
        selectedDays: Set<String>.from(selectedDays), // inherit days
      ));
    });
  }

  void removeScheduleBlock(int index) {
    setState(() {
      scheduleBlocks.removeAt(index);
    });
  }

  Future<void> pickDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Medication')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Medication Name'),
            ),
            TextField(
              controller: dosageController,
              decoration: const InputDecoration(labelText: 'Dosage'),
            ),
            TextField(
              controller: modeController,
              decoration: const InputDecoration(labelText: 'Mode of Intake'),
            ),
            TextField(
              controller: mealTimingController,
              decoration: const InputDecoration(labelText: 'Meal Timing'),
            ),
            TextField(
              controller: startDateController,
              readOnly: true,
              onTap: () => pickDate(context, startDateController),
              decoration: const InputDecoration(labelText: 'Start Date'),
            ),
            TextField(
              controller: endDateController,
              readOnly: true,
              onTap:
                  neverEnds ? null : () => pickDate(context, endDateController),
              decoration: const InputDecoration(labelText: 'End Date'),
            ),
            Row(
              children: [
                Checkbox(
                  value: neverEnds,
                  onChanged: (val) {
                    setState(() {
                      neverEnds = val ?? false;
                      if (neverEnds) endDateController.clear();
                    });
                  },
                ),
                const Text('Never (Leave End Date empty)'),
              ],
            ),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            const Text('Select Days'),
            Wrap(
              spacing: 8,
              children: daysOfWeek.map((day) {
                final selected = selectedDays.contains(day);
                return ChoiceChip(
                  label: Text(day),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      selected
                          ? selectedDays.remove(day)
                          : selectedDays.add(day);
                    });
                  },
                );
              }).toList(),
            ),
            ...scheduleBlocks.asMap().entries.map((entry) {
              final index = entry.key;
              final block = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: block.time,
                          );
                          if (picked != null) {
                            setState(() => block.time = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Time'),
                          child: Text(block.time.format(context)),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removeScheduleBlock(index),
                    ),
                  ],
                ),
              );
            }).toList(),
            ElevatedButton(
              onPressed: addScheduleBlock,
              child: const Text('+ Add Time'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  bool changed = false;

                  if (isMedicationChanged()) {
                    await submitMedicationChanges();
                    changed = true;
                  }

                  if (isScheduleChanged()) {
                    await submitScheduleUpdates();
                    changed = true;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        changed ? '✅ Changes saved.' : 'No changes detected.',
                      ),
                    ),
                  );
                  ElevatedButton(
                    onPressed: () async {
                      bool changed = false;
                      try {
                        if (isMedicationChanged()) {
                          await submitMedicationChanges();
                          changed = true;
                        }

                        if (isScheduleChanged()) {
                          await submitScheduleUpdates();
                          changed = true;
                        }

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              changed
                                  ? '✅ Changes saved.'
                                  : 'No changes detected.',
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('❌ Error: $e')),
                        );
                      }

                      if (changed && mounted) {
                        Navigator.pop(
                            context, true); // Pass `true` to signal refresh
                      }
                    },
                    child: const Text('Save Changes'),
                  );

                  if (changed) Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('❌ Error: $e')),
                  );
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleBlockData {
  int scheduleId;
  TimeOfDay time = TimeOfDay.now();
  TimeOfDay originalTime = TimeOfDay.now(); // ✅ Track original time

  Set<String> selectedDays = {};
  Set<String> originalSelectedDays = {};

  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  ScheduleBlockData({
    this.scheduleId = -1,
    Set<String>? selectedDays,
  }) {
    if (selectedDays != null) {
      this.selectedDays = selectedDays;
      originalSelectedDays = Set.from(selectedDays); // For change tracking
    }
  }

  static ScheduleBlockData fromJson(Map<String, dynamic> json) {
    final block = ScheduleBlockData(scheduleId: json['schedule_id']);

    if (json['time'] != null) {
      final timeParts = json['time'].split(":");
      final parsedTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
      block.time = parsedTime;
      block.originalTime = parsedTime; // ✅ store original time
    }

    final dayShort = json['day']?.substring(0, 2).toUpperCase();
    if (dayShort != null && dayShort.isNotEmpty) {
      block.selectedDays.add(dayShort);
      block.originalSelectedDays.add(dayShort);
    }

    return block;
  }

  Map<String, dynamic> toJson({
    required int elderlyId,
    required int medicationId,
    required DateTime startDate,
    DateTime? endDate,
    required int quantity,
    required String day,
  }) {
    return {
      'elderly_id': elderlyId,
      'medication_id': medicationId,
      'start_date': DateFormat('yyyy-MM-dd').format(startDate),
      'end_date':
          endDate != null ? DateFormat('yyyy-MM-dd').format(endDate) : null,
      'quantity': quantity,
      'time':
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00',
      'day': day,
    };
  }
}
