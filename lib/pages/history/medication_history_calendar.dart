import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'medication_list_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MedicationHistoryPage extends StatefulWidget {
  final int elderlyId;

  const MedicationHistoryPage({super.key, required this.elderlyId});

  @override
  _MedicationHistoryPageState createState() => _MedicationHistoryPageState();
}

class _MedicationHistoryPageState extends State<MedicationHistoryPage> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  Map<DateTime, int> dailyDisciplinePercent = {};

  @override
  void initState() {
    super.initState();
    fetchDisciplinePercent();
  }

  Future<void> fetchDisciplinePercent() async {
    try {
      final response = await http.get(
        Uri.parse('http://54.254.89.173:80/api/medication_summary/${widget.elderlyId}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final Map<String, dynamic> summary = data['summary'];

        setState(() {
          dailyDisciplinePercent = summary.map((key, value) => MapEntry(DateTime.parse(key), value));
        });
      } else {
        print('Failed to fetch summary: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching summary: $e');
    }
  }

  Widget buildDateCell(DateTime date, int? percent, {bool isToday = false, bool isSelected = false}) {
    Color bgColor;
    if (percent == null) {
      bgColor = const Color(0xFFF7F4F2);
    } else if (percent == 100) {
      bgColor = const Color(0xFF9FCB7C); // Taken on time
    } else if (percent >= 50) {
      bgColor = const Color(0xFFFFD966); // Some missed
    } else {
      bgColor = const Color(0xFFFF8040); // Missed all
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: isToday || isSelected
            ? Border.all(color: const Color(0xFF4B3425), width: isToday ? 2 : 1.2)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        '${date.day}',
        style: const TextStyle(
          color: Color(0xFF4B3425),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String monthAndYear = DateFormat('MMMM yyyy').format(_focusedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Calendar',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF4B3425),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthAndYear,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4B3425),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _focusedDate = DateTime.now();
                        _selectedDate = DateTime.now();
                      });
                    },
                    child: const Text('Today', style: TextStyle(color: Color(0xFF4B3425))),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xFF4B3425), width: 1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDate,
                  selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDate = selectedDay;
                      _focusedDate = focusedDay;
                    });

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MedicationListPage(
                          elderlyId: widget.elderlyId,
                          selectedDate: _selectedDate,
                        ),
                      ),
                    );
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDate = focusedDay;
                    });
                  },
                  headerVisible: false,
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: Color(0xFF4B3425), fontWeight: FontWeight.bold),
                    weekendStyle: TextStyle(color: Color(0xFF4B3425), fontWeight: FontWeight.bold),
                  ),
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: const Color(0xFFF7F4F2),
                      border: Border.all(color: Color(0xFF4B3425), width: 2),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    selectedDecoration: BoxDecoration(
                      border: Border.all(color: Color(0xFF4B3425), width: 1.2),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    defaultDecoration: BoxDecoration(
                      color: Color(0xFFF7F4F2),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    weekendDecoration: BoxDecoration(
                      color: Color(0xFFF7F4F2),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    outsideDecoration: BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, date, _) => buildDateCell(date, dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)]),
                    todayBuilder: (context, date, _) => buildDateCell(date, dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)], isToday: true),
                    selectedBuilder: (context, date, _) => buildDateCell(date, dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)], isSelected: true),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select a date to view medication history',
                style: TextStyle(fontSize: 16, color: Color(0xFF4B3425)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  _LegendItem(color: Color(0xFF9FCB7C), label: 'Taken'),
                  _LegendItem(color: Color(0xFFFFD966), label: 'Some Missed'),
                  _LegendItem(color: Color(0xFFFF8040), label: 'Missed'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Color(0xFF4B3425))),
      ],
    );
  }
}
