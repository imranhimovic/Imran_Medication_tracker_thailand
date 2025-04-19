import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:medicine_tracker/pages/medication/add_medication_page4.dart';
import 'package:intl/intl.dart';
import 'package:medicine_tracker/widgets/buttons/buttons.dart';
import 'package:medicine_tracker/widgets/headings/heading1.dart';
import 'package:medicine_tracker/widgets/options/custom_questions.dart';
import 'package:medicine_tracker/widgets/buttons/custom_buttons.dart';

class AddMedicationPage23 extends StatefulWidget {
  final int elderlyId;
  final int medicationId;
  final String dosage;
  final String mealTiming; // ✅ added

  const AddMedicationPage23({
    super.key,
    required this.elderlyId,
    required this.medicationId,
    required this.dosage,
    required this.mealTiming, // ✅ added
  });

  @override
  _AddMedicationPage23State createState() => _AddMedicationPage23State();
}

class _AddMedicationPage23State extends State<AddMedicationPage23> {
  List<TimeOfDay> times = [_getRoundedCurrentTime()];
  List<String> amPmSelections = ['AM'];
  final TextEditingController quantityController = TextEditingController();

  List<String> selectedDays = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  String formatTimeTo24HourWithSeconds(TimeOfDay time, String amPm) {
    int hour = time.hour;
    if (amPm == 'AM' && hour == 12) hour = 0;
    if (amPm == 'PM' && hour < 12) hour += 12;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
  }

  static TimeOfDay _getRoundedCurrentTime() {
    final now = DateTime.now();
    int minute = now.minute;
    int roundedMinutes = ((minute + 4) ~/ 5) * 5;

    int hour = now.hour;
    if (roundedMinutes == 60) {
      roundedMinutes = 0;
      hour = (hour + 1) % 24; // wrap around after 23
    }

    return TimeOfDay(hour: hour, minute: roundedMinutes);
  }

  void _addTimeField() {
    setState(() {
      times.add(_getRoundedCurrentTime());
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
                    setState(() {
                      int hour = (selectedHour + 1) % 12;
                      if (hour == 12) hour = 0;
                      times[index] = TimeOfDay(
                        hour: hour,
                        minute: times[index].minute,
                      );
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
                      times[index] = TimeOfDay(
                        hour: times[index].hour,
                        minute: minute,
                      );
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

  void _navigateToNextPage() async {
    List<Map<String, dynamic>> medicationSchedule = [];

    for (int i = 0; i < times.length; i++) {
      TimeOfDay time = times[i];
      String amPm = amPmSelections[i];
      for (var day in selectedDays) {
        medicationSchedule.add({
          'time': formatTimeTo24HourWithSeconds(time, amPm),
          'quantity': quantityController.text,
          'day': day,
          'medication_id': widget.medicationId,
          'meal_timing': widget.mealTiming,
        });
      }
      print("📋 Schedule entry: ${medicationSchedule[i]}");
    }
    print("🧭 Navigating to Page 4 with medicationId: ${widget.medicationId}");
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicationPage4(
          elderlyId: widget.elderlyId,
          medicationId: widget.medicationId,
          medicationSchedule: medicationSchedule,
          mealTiming: widget.mealTiming,
        ),
      ),
    );

    if (result == true) {
      Navigator.pop(context, true); // ✅ go back to HomePage
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Heading1(text: 'Medication Time & Days')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add your schedule of medicine',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              CustomTextInputCard(
                controller: quantityController,
                label: 'Quantity',
                hint: '1',
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter quantity' : null,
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
                    ],
                  ),
                ),
              SizedBox(height: 8,),
              StyledButton(
                onPressed: _addTimeField,
                text: 'Add Another Time',
              ),
              const SizedBox(height: 24),
              const Text(
                'Select Days',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
              ),
              SizedBox(height: 4,),
              CustomDaySelector(
                options: daysOfWeek,
                selectedValues: selectedDays,
                onSelectionChanged: _onDaySelected,
              ),
              const SizedBox(height: 24),
              StyledButton(text: 'Next', onPressed: _navigateToNextPage),

            ],
          ),
        ),
      ),
    );
  }
}
