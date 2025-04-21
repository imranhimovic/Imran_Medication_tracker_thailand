import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:medicine_tracker/pages/medication/add_medication_page4.dart';
import 'package:medicine_tracker/widgets/buttons/buttons.dart';
import 'package:medicine_tracker/widgets/headings/heading1.dart';
import 'package:medicine_tracker/widgets/options/custom_questions.dart';
import 'package:medicine_tracker/widgets/buttons/custom_buttons.dart';

class AddMedicationPage23 extends StatefulWidget {
  final int elderlyId;
  final int medicationId;
  final String dosage;
  final String mealTiming;

  const AddMedicationPage23({
    super.key,
    required this.elderlyId,
    required this.medicationId,
    required this.dosage,
    required this.mealTiming,
  });

  @override
  _AddMedicationPage23State createState() => _AddMedicationPage23State();
}

class _AddMedicationPage23State extends State<AddMedicationPage23> {
  List<TimeOfDay> times = [_getRoundedCurrentTime()];
  final TextEditingController quantityController = TextEditingController();
  List<String> selectedDays = [];
  final List<String> daysOfWeek = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  static TimeOfDay _getRoundedCurrentTime() {
    final now = DateTime.now();
    int minute = now.minute;
    int roundedMinutes = ((minute + 4) ~/ 5) * 5;
    int hour = now.hour;

    if (roundedMinutes == 60) {
      roundedMinutes = 0;
      hour = (hour + 1) % 24;
    }

    return TimeOfDay(hour: hour, minute: roundedMinutes);
  }

  String formatTimeTo24HourWithSeconds(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
  }

  void _addTimeField() {
    setState(() {
      times.add(_getRoundedCurrentTime());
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
    int currentHour = times[index].hour;
    int initialHour12 = currentHour % 12 == 0 ? 12 : currentHour % 12;
    bool isPM = currentHour >= 12;
    int selectedHour = initialHour12;
    int selectedMinute = times[index].minute;
    bool selectedIsPM = isPM;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SizedBox(
          height: 350,
          child: Column(
            children: [
              Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextButton(
                  onPressed: () {
                    int finalHour = selectedHour % 12;
                    if (selectedIsPM) finalHour += 12;
                    if (!selectedIsPM && finalHour == 12) finalHour = 0;

                    setState(() {
                      times[index] = TimeOfDay(hour: finalHour, minute: selectedMinute);
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Confirm'),
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: selectedHour - 1,
                        ),
                        itemExtent: 32,
                        onSelectedItemChanged: (value) {
                          selectedHour = value + 1;
                        },
                        children: List.generate(12, (i) {
                          final hourText = (i + 1).toString().padLeft(2, '0');
                          return Center(child: Text(hourText));
                        }),
                      ),
                    ),
                    const Text(":", style: TextStyle(fontSize: 24)),
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: selectedMinute ~/ 5,
                        ),
                        itemExtent: 32,
                        onSelectedItemChanged: (value) {
                          selectedMinute = value * 5;
                        },
                        children: List.generate(12, (i) {
                          final minuteText = (i * 5).toString().padLeft(2, '0');
                          return Center(child: Text(minuteText));
                        }),
                      ),
                    ),
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: isPM ? 1 : 0,
                        ),
                        itemExtent: 32,
                        onSelectedItemChanged: (index) {
                          selectedIsPM = index == 1;
                        },
                        children: const [
                          Center(child: Text('AM')),
                          Center(child: Text('PM')),
                        ],
                      ),
                    ),
                  ],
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
      for (var day in selectedDays) {
        medicationSchedule.add({
          'time': formatTimeTo24HourWithSeconds(times[i]),
          'quantity': quantityController.text,
          'day': day,
          'medication_id': widget.medicationId,
          'meal_timing': widget.mealTiming,
        });
      }
    }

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
      Navigator.pop(context, true);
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
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              CustomTextInputCard(
                controller: quantityController,
                label: 'Quantity',
                hint: '1',
                validator: (value) => value == null || value.isEmpty ? 'Enter quantity' : null,
              ),
              const SizedBox(height: 24),
              const Text('Time', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              for (int i = 0; i < times.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: GestureDetector(
                    onTap: () => _showCupertinoTimePicker(i),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                          const Row(
                            children: [
                              Icon(Icons.access_time, color: Colors.grey),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_drop_down, color: Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              StyledButton(
                onPressed: _addTimeField,
                text: 'Add Another Time',
              ),
              const SizedBox(height: 24),
              const Text('Select Days', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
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
