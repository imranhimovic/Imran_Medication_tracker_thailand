import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../buttons/custom_buttons.dart';

class BloodPressureModalContent extends StatefulWidget {
  final int historyId;
  const BloodPressureModalContent({super.key, required this.historyId});

  @override
  State<BloodPressureModalContent> createState() =>
      _BloodPressureModalContentState();
}

class _BloodPressureModalContentState extends State<BloodPressureModalContent> {
  final TextEditingController systolicController = TextEditingController();
  final TextEditingController diastolicController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  bool isSubmitting = false;

  Future<void> submit() async {
    setState(() => isSubmitting = true);

    final systolic = systolicController.text.trim();
    final diastolic = diastolicController.text.trim();
    final pulse = pulseController.text.trim();

    print(
        'Submitting → systolic: $systolic, diastolic: $diastolic, pulse: $pulse');

    final url = Uri.parse(
        'http://54.254.89.173/api/activity_history/blood_pressure/${widget.historyId}');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systolic': int.tryParse(systolic),
          'diastolic': int.tryParse(diastolic),
          'pulse': int.tryParse(pulse),
          'status': 'Performed', // ✅ REQUIRED by the backend
        }),
      );

      print('Response → ${response.statusCode}, Body: ${response.body}');

      if (response.statusCode == 200) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Exception → $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Blood Pressure',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: systolicController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Systolic'),
          ),
          TextField(
            controller: diastolicController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Diastolic'),
          ),
          TextField(
            controller: pulseController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pulse'),
          ),
          const SizedBox(height: 20),
          CustomMissedActivityButton(
            text: 'Measured',
            onPressed: submit,
            loading: isSubmitting,
            shouldOpenDialog: false,
          ),
        ],
      ),
    );
  }
}

class BloodSugarModalContent extends StatefulWidget {
  final int historyId;
  const BloodSugarModalContent({super.key, required this.historyId});

  @override
  State<BloodSugarModalContent> createState() => _BloodSugarModalContentState();
}

class _BloodSugarModalContentState extends State<BloodSugarModalContent> {
  final TextEditingController sugarController = TextEditingController();
  bool isSubmitting = false;

  Future<void> submit() async {
    setState(() => isSubmitting = true);

    final sugarLevel = sugarController.text.trim();
    print('Submitting sugar level → $sugarLevel');

    final url = Uri.parse(
        'http://54.254.89.173/api/activity_history/blood_sugar/${widget.historyId}');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'sugar_level': int.tryParse(sugarLevel),
          'status': 'Performed', // ✅ REQUIRED
          'note': null // Optional, pass null or use an input if needed
        }),
      );

      print('Response → ${response.statusCode}, Body: ${response.body}');

      if (response.statusCode == 200) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Exception → $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Blood Sugar Level',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: sugarController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Sugar Level'),
          ),
          const SizedBox(height: 20),
          CustomMissedActivityButton(
            text: 'Measured',
            onPressed: submit,
            loading: isSubmitting,
            shouldOpenDialog: false,
          ),
        ],
      ),
    );
  }
}
