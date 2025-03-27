import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'add_activity_page4.dart'; // Import the next page
import 'package:intl/intl.dart';

class AddActivityPage23 extends StatefulWidget {
  final int elderlyId;
  final int activityId;

  const AddActivityPage23({
    super.key,
    required this.elderlyId,
    required this.activityId,
  });

  @override
  _AddActivityPage23State createState() => _AddActivityPage23State();
}

class _AddActivityPage23State extends State<AddActivityPage23> {
  List<TimeOfDay> times = [TimeOfDay.now()];
  List<String> amPmSelections = ['AM'];
  final List<String> selectedDays = [];
  final List<String> daysOfWeek = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  String formatTimeTo24HourWithSeconds(TimeOfDay time, String amPm) {
    int hour = time.hour;
    if (amPm == 'AM' && hour == 12) hour = 0;
    if (amPm == 'PM' && hour < 12) hour += 12;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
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
  void _navigateToNextPage() {
    List<Map<String, dynamic>> activitySchedule = [];

    for (int i = 0; i < times.length; i++) {
      TimeOfDay time = times[i];
      String amPm = amPmSelections[i];
      for (var day in selectedDays) {
        activitySchedule.add({
          'time': formatTimeTo24HourWithSeconds(time, amPm),
          'day': day,
          'activity_id': widget.activityId,
        });
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityPage4(
          elderlyId: widget.elderlyId,
          activityId: widget.activityId,
          activitySchedule: activitySchedule,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity Time & Days')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Time & Days',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < times.length; i++)
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showCupertinoTimePicker(i),
                        child: Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: amPmSelections[i],
                      onChanged: (value) {
                        setState(() {
                          amPmSelections[i] = value!;
                        });
                      },
                      items: ['AM', 'PM']
                          .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                          .toList(),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _addTimeField,
                child: const Text('Add Time'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Days',
                style: TextStyle(fontSize: 16),
              ),
              Wrap(
                spacing: 8,
                children: daysOfWeek.map((day) {
                  final isSelected = selectedDays.contains(day);
                  return ChoiceChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (selected) {
                      _onDaySelected(day, selected);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton(
                  onPressed: _navigateToNextPage,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
