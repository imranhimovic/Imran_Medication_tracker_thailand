import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'medication_list_page.dart';

class MedicationHistoryPage extends StatefulWidget {
  final int elderlyId;

  const MedicationHistoryPage({super.key, required this.elderlyId});

  @override
  _MedicationHistoryPageState createState() => _MedicationHistoryPageState();
}

class _MedicationHistoryPageState extends State<MedicationHistoryPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Medication History')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _selectedDate,
            selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDate = selectedDay;
              });

              // Navigate to Medication List Page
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
          ),
          SizedBox(height: 16),
          Text(
            'Select a date to view medication history',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
