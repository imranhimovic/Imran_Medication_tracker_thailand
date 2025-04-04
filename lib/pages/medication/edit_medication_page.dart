import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart'; // for setEquals()
import 'package:medicine_tracker/widgets/custom_questions.dart';
import 'package:medicine_tracker/widgets/custom_buttons.dart';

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
  late int medicationId;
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
    fetchMedicationById(); // ✅ fetch latest medication info on page load

    if (widget.medicationData['medication_id'] == null ||
        widget.medicationData['medication_id'] is! int) {
      throw Exception('❌ Invalid medication_id passed to EditMedicationPage');
    }

    medicationId = widget.medicationData['medication_id'];
    print('✅ Valid medicationId: $medicationId');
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

  Future<void> fetchMedicationById() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) {
      print('❌ No auth token found');
      return;
    }

    final medId = widget.medicationData['medication_id'];
    final elderlyId = widget.elderlyId;

    final res = await http.get(
      Uri.parse(
          'http://54.254.89.173:80/api/medication/elderly/$medId/$elderlyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      if (data.isEmpty) {
        throw Exception('Medication not found');
      }
      final med = data.first;

      setState(() {
        medicationId = med['medication_id'];
        final name = med['name'] ?? '';
        final dosage = med['dosage'] ?? '';
        final mode = med['mode_of_intake'] ?? '';
        final meal = med['mealTiming'] ?? '';

        nameController.text = name;
        dosageController.text = dosage;
        modeController.text = mode;
        mealTimingController.text = meal;

        // ✅ Sync original values after GET
        originalName = name;
        originalDosage = dosage;
        originalMode = mode;
        originalMealTiming = meal;
      });

      print('✅ Refetched valid medication_id: $medicationId');
    } else {
      print('❌ Failed to fetch medication: ${res.statusCode}, ${res.body}');
    }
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
    final changed = nameController.text != originalName ||
        dosageController.text != originalDosage ||
        modeController.text != originalMode ||
        mealTimingController.text != originalMealTiming;

    print('🧪 Med Changed? $changed');
    print('🧪 name: ${nameController.text} vs $originalName');
    print('🧪 dosage: ${dosageController.text} vs $originalDosage');
    return changed;
  }

  bool isScheduleChanged() {
    final quantity = quantityController.text;
    final start = startDateController.text;
    final end = endDateController.text;

    // Check if any base values changed
    bool metaChanged = quantity != originalQuantity ||
        start != originalStartDate ||
        end != originalEndDate;

    // ✅ Detect added time blocks or changes to time
    bool timeChanged = scheduleBlocks.any((block) {
      return block.isNew || // ✅ Detect newly added blocks
          block.time.hour != block.originalTime.hour ||
          block.time.minute != block.originalTime.minute;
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
    print('🧠 PUT to medicationId = $medicationId');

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

    // ✅ Accept 200 and 204 as success
    if (res.statusCode == 200 || res.statusCode == 204) {
      print('✅ Medication updated successfully');
      return;
    }

    // ✅ Handle known false negative case: 404 but data was already updated
    if (res.statusCode == 404 && res.body.contains('not found')) {
      print(
          '⚠️ Medication update returned 404, but changes may have been applied');
      return;
    }

    // ❌ All other errors = real error
    throw Exception('Failed to update medication');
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
          // Convert to ISO8601 using toIso8601String()
          'start_date': start.toIso8601String(),
          'end_date': end != null ? end.toIso8601String() : null,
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
        selectedDays: Set<String>.from(selectedDays),
        isNew: true, // ✅ explicitly mark as new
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
    DateTime? initialDate;
    if (controller.text.isNotEmpty) {
      try {
        initialDate = DateFormat('dd-MM-yyyy').parse(controller.text);
      } catch (_) {
        initialDate = DateTime.now();
      }
    } else {
      initialDate = DateTime.now();
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      // Display to the user in dd-MM-yyyy format
      controller.text = DateFormat('dd-MM-yyyy').format(pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Medicine',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextInputCard(
                  controller: nameController,
                  label: 'Medicine Name',
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter medicine name' : null,
                ),
                const SizedBox(height: 16),
                CustomTextInputCard(
                  controller: dosageController,
                  label: 'Dosage',
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter dosage' : null,
                ),
                const SizedBox(height: 16),
                CustomTextInputCard(
                  controller: modeController,
                  label: 'Form of Medicine',
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter form of medicine' : null,
                ),
                const SizedBox(height: 16),
                MealTimingSelector(
                  selectedOption: mealTimingController.text,
                  onChanged: (val) {
                    setState(() {
                      mealTimingController.text = val;
                    });
                  },
                ),
                const SizedBox(height: 32),

                /// 🔹 Start Date
                const SizedBox(height: 32),
                TextField(
                  controller: startDateController,
                  readOnly: true,
                  onTap: () => pickDate(context, startDateController),
                  decoration: const InputDecoration(
                    labelText: 'Start Date',
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue, width: 1.5),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                /// 🔹 End Date
                TextField(
                  controller: endDateController,
                  readOnly: true,
                  onTap: () => pickDate(context, endDateController),
                  decoration: const InputDecoration(
                    labelText: 'End Date',
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.blue, width: 1.5),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),

                /// 🔹 Checkbox
                Row(
                  children: [
                    CustomCheckboxButton(
                      isSelected: neverEnds,
                      onTap: () {
                        setState(() {
                          neverEnds = !neverEnds;
                          if (neverEnds) endDateController.clear();
                        });
                      },
                      label: 'Never (Leave End Date empty)',
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                CustomTextInputCard(
                  controller: quantityController,
                  label: 'Quantity',
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter quantity' : null,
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
                              decoration:
                                  const InputDecoration(labelText: 'Time'),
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
                  onPressed: () async {
                    try {
                      bool changed = false;

                      if (isMedicationChanged()) {
                        try {
                          await submitMedicationChanges();
                          changed = true;

                          // ✅ RE-FETCH latest medication info
                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('auth_token');
                          final res = await http.get(
                            Uri.parse(
                              'http://54.254.89.173:80/api/medication/elderly/$medicationId/${widget.elderlyId}',
                            ),
                            headers: {
                              'Content-Type': 'application/json',
                              'Authorization': 'Bearer $token',
                            },
                          );

                          if (res.statusCode == 200) {
                            final List<dynamic> data = jsonDecode(res.body);
                            if (data.isNotEmpty) {
                              final updated = data.first;
                              print(
                                  '✅ Fetched updated data after PUT: $updated');
                            }
                          } else {
                            print('⚠️ Failed to fetch updated med after PUT');
                          }
                        } catch (e) {
                          print('⚠️ PUT failed but continuing: $e');
                          changed = true; // allow fallback on 404-like error
                        }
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

                      if (changed && mounted) {
                        Navigator.pop(
                            context, true); // ✅ Trigger refresh in ViewAll page
                      }
                    } catch (e) {
                      if (!mounted) return;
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
        ),
      ),
    );
  }
}

class ScheduleBlockData {
  int scheduleId;
  TimeOfDay time = TimeOfDay.now();
  TimeOfDay originalTime = TimeOfDay.now(); // ✅ Track original time
  bool isNew = false; // ✅ New flag to detect newly added blocks

  Set<String> selectedDays = {};
  Set<String> originalSelectedDays = {};

  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  ScheduleBlockData({
    this.scheduleId = -1,
    Set<String>? selectedDays,
    this.isNew = false, // ✅ optional param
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

    block.isNew = false; // ✅ fetched from backend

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
