import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'add_activity_page2+3.dart'; // Import the next page

class AddActivityPage1 extends StatefulWidget {
  final int elderlyId;

  const AddActivityPage1({super.key, required this.elderlyId});

  @override
  State<AddActivityPage1> createState() => _AddActivityPage1State();
}

class _AddActivityPage1State extends State<AddActivityPage1> {
  String? selectedActivityType; // Stores the selected activity type
  int? activityId; // Stores the fetched activity ID

  // Function to handle activity type selection
  void _selectActivityType(String activityType) {
    setState(() {
      selectedActivityType = activityType;
    });
  }

  // Function to send the selected activity type to the backend
  Future<void> _submitActivityType() async {
    if (selectedActivityType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an activity type')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(
            'http://54.254.89.173:80/api/activity/elderly/${widget.elderlyId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'activity_type': selectedActivityType}),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        setState(() {
          activityId = responseData['activity_id'];
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Activity created successfully')),
        );

        // Navigate to the next page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddActivityPage23(
              elderlyId: widget.elderlyId,
              activityId: activityId!,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create activity')),
        );
        print('❌ Server error response: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
      print('❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Activity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Activity Type',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectActivityType('Blood Pressure'),
                    child: Card(
                      elevation: 4,
                      color: selectedActivityType == 'Blood Pressure'
                          ? Colors.blue.shade100
                          : Colors.white,
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/Blood Pressure.jpg', // Replace with your image path
                            height: 100,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Blood Pressure',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectActivityType('Blood Sugar Level'),
                    child: Card(
                      elevation: 4,
                      color: selectedActivityType == 'Blood Sugar Level'
                          ? Colors.blue.shade100
                          : Colors.white,
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/Blood_sugar.jpg', // Replace with your image path
                            height: 100,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Blood Sugar',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.bottomRight,
              child: ElevatedButton(
                onPressed: _submitActivityType,
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
