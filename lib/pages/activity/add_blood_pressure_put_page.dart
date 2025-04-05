import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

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
  List<Map<String, dynamic>> scheduleData = [];

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
  }

  Future<void> _fetchSchedule() async {
    final url = Uri.parse(
        'http://54.254.89.173/api/schedule/elderly/${widget.elderlyId}');
    try {
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        print("[GET] Schedule Data: $data");

        final filtered = (data as List)
            .where((entry) => entry['activity_id'] == widget.activityId)
            .map((entry) => entry as Map<String, dynamic>)
            .toList();

        setState(() {
          scheduleData = filtered;
          isLoading = false;
        });
      } else {
        print("[GET] Failed: ${res.statusCode} ${res.body}");
      }
    } catch (e) {
      print('[ERROR] Fetch schedule failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Blood Pressure Schedule')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: scheduleData.length,
              itemBuilder: (context, index) {
                final item = scheduleData[index];
                return ListTile(
                  title: Text('${item['day']} at ${item['time']}'),
                  subtitle: Text(
                      'Start: ${item['start_date']}  End: ${item['end_date'] ?? "-"}'),
                );
              },
            ),
    );
  }
}
