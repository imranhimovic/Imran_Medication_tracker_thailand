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
  List<ScheduleBlockData> initialScheduleBlocks = [];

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
        initialScheduleBlocks = groupedByTime.values
            .map((block) => block.copy())
            .toList(); // store a copy for comparison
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

    // Step 1: Check if any base values changed
    bool metaChanged = quantity != originalQuantity ||
        start != originalStartDate ||
        end != originalEndDate;
    if (metaChanged) return true;

    // Step 2: Convert schedule blocks to comparable sets
    final currentSet = scheduleBlocks
        .map((block) => json.encode(block.toComparableMap()))
        .toSet();
    final initialSet = initialScheduleBlocks
        .map((block) => json.encode(block.toComparableMap()))
        .toSet();

    // Step 3: Compare for added/removed/edited time blocks
    return !setEquals(currentSet, initialSet);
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
        child: Stack(
          children: [
            /// 🔹 Scrollable form content
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                      validator: (value) => value!.isEmpty
                          ? 'Please enter form of medicine'
                          : null,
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

                    /// Divider before Edit Schedule
                    const Divider(thickness: 1.2, color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'Edit Schedule',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 32),
                    const Text(
                      'Start Date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Focus(
                      onFocusChange: (hasFocus) => setState(() {}),
                      child: TextField(
                        controller: startDateController,
                        readOnly: true,
                        onTap: () => pickDate(context, startDateController),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.normal,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xFFF9F6F9),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.grey, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.blue, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'End Date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Focus(
                      onFocusChange: (hasFocus) => setState(() {}),
                      child: TextField(
                        controller: endDateController,
                        readOnly: true,
                        onTap: () => pickDate(context, endDateController),
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.normal,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xFFF9F6F9),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.grey, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: Colors.blue, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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
                    const Text(
                      'Select Days',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: daysOfWeek.map((day) {
                        final selected = selectedDays.contains(day);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selected
                                  ? selectedDays.remove(day)
                                  : selectedDays.add(day);
                            });
                          },
                          child: Container(
                            width: 48,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? Colors.blue : Colors.white,
                              border: Border.all(
                                color: selected ? Colors.blue : Colors.grey,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              day,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black54,
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Text(
                      'Time',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.normal),
                    ),
                    const SizedBox(height: 8),
                    ...scheduleBlocks.asMap().entries.map((entry) {
                      final index = entry.key;
                      final block = entry.value;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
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
                                child: Container(
                                  height: 56,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF9F6F9),
                                    border: Border.all(
                                        color: Colors.grey, width: 1.5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        block.time.format(context),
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
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => removeScheduleBlock(index),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 12),
                    CustomPrimaryButton(
                      text: 'Add Time',
                      onPressed: addScheduleBlock,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            /// 🔹 Fixed Save Changes Button
            Positioned(
              right: 16,
              bottom: 16,
              child: CustomPrimaryButton(
                text: 'Save Changes',
                onPressed: () async {
                  try {
                    bool changed = false;

                    if (isMedicationChanged()) {
                      try {
                        await submitMedicationChanges();
                        changed = true;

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
                            print('✅ Fetched updated data after PUT: $updated');
                          }
                        }
                      } catch (e) {
                        print('⚠️ PUT failed but continuing: $e');
                        changed = true;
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
                          changed ? '✅ Changes saved.' : 'No changes detected.',
                        ),
                      ),
                    );

                    if (changed && mounted) {
                      Navigator.pop(context, true);
                    }
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('❌ Error: $e')),
                    );
                  }
                },
              ),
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

  ScheduleBlockData copy() {
    return ScheduleBlockData(
      scheduleId: scheduleId,
      selectedDays: Set.from(selectedDays),
      isNew: isNew,
    )
      ..time = time
      ..originalTime = originalTime
      ..originalSelectedDays = Set.from(originalSelectedDays);
  }

  /// ✅ Used in isScheduleChanged() to detect meaningful changes
  Map<String, dynamic> toComparableMap() {
    return {
      'time':
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      'days': selectedDays.toList()..sort(), // for consistent comparison
    };
  }
}
