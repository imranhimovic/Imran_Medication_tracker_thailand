import 'package:flutter/material.dart';
import 'package:medicine_tracker/widgets/buttons/buttons.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../medication/missed_medication_page.dart';
import '../medication/view_all_medication_page.dart';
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
          dailyDisciplinePercent = summary.map(
                (key, value) => MapEntry(DateTime.parse(key).toUtc(), value),
          );
        });
      } else {
        print('Failed to fetch summary: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching summary: $e');
    }
  }

  Widget buildDateCell(DateTime date, int? percent, {bool isToday = false}) {
    Color? bgColor;
    if (percent == 100) {
      bgColor = const Color(0xFF9BB068); // Taken
    } else if (percent != null && percent >= 50) {
      bgColor = const Color(0xFFFFCE5C); // Some missed
    } else if (percent != null && percent < 50) {
      bgColor = const Color(0xFFFE814B); // Missed
    }

    return Container(
      margin: const EdgeInsets.all(2),
      width: 45,
      height: 45,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFF7F4F2),
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: Color(0xFF4B3425), width: 2) : null,
      ),
      child: Text(
        '${date.day}',
        style: TextStyle(
          fontSize: 20,
          fontWeight: isToday ? FontWeight.w900 : FontWeight.w500,
          color: const Color(0xFF4B3425),
        ),
      ),
    );
  }

  Future<void> navigateToViewAllMedication() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ViewAllMedicationPage(elderlyId: widget.elderlyId),
      ),
    );
  }

  Future<void> navigateToMissedMedicationPage() async {
    final autoLogUrl =
        'http://54.254.89.173:80/api/auto_log_missed_schedules/${widget.elderlyId}';
    try {
      final response = await http.get(Uri.parse(autoLogUrl));
      print('📡 Auto log response: ${response.statusCode}');
    } catch (e) {
      print('❌ Failed to auto-log missed schedules: $e');
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MissedMedicationPage(elderlyId: widget.elderlyId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String monthAndYear = DateFormat('MMM, yyyy').format(_focusedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                 const Center(
                    child: Text(
                      'Calendar',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4B3425),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                    IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4B3425)), onPressed: () {  },),
                        Text(
                          monthAndYear,
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, color: Color(0xFF4B3425)),
                          onPressed: () {
                            // Handle next month logic
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Calendar
              Container(
                decoration: BoxDecoration(

                  color: Colors.white,
                  border: Border.all(color: Color(0xFF4B3425), width: 1),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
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
                    weekdayStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B3425),
                    ),
                    weekendStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B3425),
                    ),
                  ),
                  calendarStyle: const CalendarStyle(
                    todayDecoration: BoxDecoration(color: Colors.transparent),
                    selectedDecoration: BoxDecoration(color: Colors.transparent),
                    defaultDecoration: BoxDecoration(color: Colors.transparent),
                    weekendDecoration: BoxDecoration(color: Colors.transparent),
                    outsideDecoration: BoxDecoration(color: Colors.transparent),
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, date, _) =>
                        buildDateCell(date.toUtc(), dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)]),
                    todayBuilder: (context, date, _) =>
                        buildDateCell(date.toUtc(), dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)], isToday: true),
                    selectedBuilder: (context, date, _) =>
                        buildDateCell(date.toUtc(), dailyDisciplinePercent[DateTime.utc(date.year, date.month, date.day)], isToday: true),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  _LegendItem(color: Color(0xFF9BB068), label: 'Taken'),
                  _LegendItem(color: Color(0xFFFFCE5C), label: 'Some Missed'),
                  _LegendItem(color: Color(0xFFFE814B), label: 'Missed'),
                ],
              ),
              SizedBox(height: 30,),
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,

                  children: [
                    StyledButton(onPressed: navigateToViewAllMedication, text: 'View All Medication'),
                    SizedBox(height: 8),
                    StyledButton(text: 'View Missed', onPressed: navigateToMissedMedicationPage,),
                  ],
                ),
              )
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
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B3425),
          ),
        ),
      ],
    );
  }
}
