import 'package:flutter/material.dart';
import 'add_blood_pressure_post_page.dart';
import 'add_blood_pressure_put_page.dart';
import 'add_blood_sugar_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddActivityPage extends StatelessWidget {
  final int elderlyId;
  const AddActivityPage({super.key, required this.elderlyId});

  Future<void> _navigateToPage({
    required BuildContext context,
    required String type,
  }) async {
    final url =
        Uri.parse('http://54.254.89.173/api/activity/elderly/$elderlyId');

    try {
      final response = await http.get(url);
      print('[GET] Requesting activity for elderlyId: $elderlyId');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('[GET] Response Data: $data');

        final bool exists = data['activity_type'] == type;
        final activityId = data['activity_id'];

        print('[LOG] Type: $type');
        print('[LOG] Exists: $exists');
        print('[LOG] Activity ID: $activityId');

        if (type == 'Blood Pressure') {
          if (exists) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddBloodPressurePutPage(
                  elderlyId: elderlyId,
                  activityId: activityId,
                ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddBloodPressurePostPage(
                  elderlyId: elderlyId,
                ),
              ),
            );
          }
        } else if (type == 'Blood Sugar Level') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddBloodSugarPage(
                elderlyId: elderlyId,
                usePut: exists,
              ),
            ),
          );
        }
      } else {
        print(
            '[GET] Failed with status: ${response.statusCode}, body: ${response.body}');
        throw Exception('Request failed');
      }
    } catch (e) {
      print('[ERROR] Exception: $e');

      if (type == 'Blood Pressure') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddBloodPressurePostPage(
              elderlyId: elderlyId,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddBloodSugarPage(
              elderlyId: elderlyId,
              usePut: false,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Add Activity',
                      style:
                          TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('What activity would you like to add?',
                        style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 48),

                    // Blood Pressure
                    SizedBox(
                      width: double.infinity,
                      height: 100,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _navigateToPage(
                          context: context,
                          type: 'Blood Pressure',
                        ),
                        child: const Text(
                          'Blood Pressure',
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                    Row(
                      children: const [
                        Expanded(
                          child: Divider(
                            color: Colors.grey,
                            thickness: 1.2,
                            endIndent: 10,
                          ),
                        ),
                        Text('or',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                                fontWeight: FontWeight.w500)),
                        Expanded(
                          child: Divider(
                            color: Colors.grey,
                            thickness: 1.2,
                            indent: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Blood Sugar
                    SizedBox(
                      width: double.infinity,
                      height: 100,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Colors.blue, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _navigateToPage(
                          context: context,
                          type: 'Blood Sugar Level',
                        ),
                        child: const Text(
                          'Blood Sugar',
                          style: TextStyle(fontSize: 20, color: Colors.blue),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
