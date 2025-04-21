import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:medicine_tracker/notifications/schedule_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/cards/custom_cards.dart';
import '../../widgets/cards/view_all_medication_card.dart';
import '../medication/edit_medication_page.dart';

class ViewAllMedicationPage extends StatefulWidget {
  final int elderlyId;

  const ViewAllMedicationPage({super.key, required this.elderlyId});

  @override
  State<ViewAllMedicationPage> createState() => _ViewAllMedicationPageState();
}

class _ViewAllMedicationPageState extends State<ViewAllMedicationPage> {
  bool isLoading = true;
  List<dynamic> medications = [];

  @override
  void initState() {
    super.initState();
    fetchMedications();
  }

  Future<void> fetchMedications() async {
    print("Fetching medications for elderlyId: ${widget.elderlyId}");
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final response = await http.get(
        Uri.parse(
            'http://54.254.89.173:80/api/medication/elderly/${widget.elderlyId}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Received data: $data");
        setState(() => medications = data);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch medications')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleEdit(dynamic med) async {
    final medId = med['medication_id'];
    if (medId == null || medId is! int) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid medication ID')),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final res = await http.get(
        Uri.parse(
          'http://54.254.89.173:80/api/medication/elderly/$medId/${widget.elderlyId}',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        if (data.isEmpty) {
          throw Exception('Medication not found');
        }
        final fullMed = data.first as Map<String, dynamic>;

        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditMedicationPage(
              elderlyId: widget.elderlyId,
              medicationData: fullMed,
            ),
          ),
        );

        if (result == true) {
          await fetchMedications();
          setState(() {});
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load medication details')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void handleDelete(int medId, String medName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        title: const Center(
          child: Text(
            'Confirm Delete',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this medication?',
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
        actions: [
          Row(
            children: [
              /// 🔹 Cancel Button (Left)
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              /// 🔹 Delete Button (Right)
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  child: const Text(
                    'Delete',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authorization token not found')),
        );
        return;
      }

      final response = await http.delete(
        Uri.parse(
          'http://54.254.89.173:80/api/medication/elderly/${widget.elderlyId}/$medId',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('🧪 DELETE Status: ${response.statusCode}');
      print('🧪 DELETE Body: ${response.body}');

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medication deleted successfully')),
        );
        await fetchMedications(); // Refresh the medication list
        // delete schedule
        ScheduleManager.deleteSchedulesByMedicationName(medName);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to delete medication (Status ${response.statusCode})',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<int, dynamic> uniqueMedications = {};
    for (var med in medications) {
      final id = med['medication_id'];
      if (id != null && !uniqueMedications.containsKey(id)) {
        uniqueMedications[id] = med;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('All Medications')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : uniqueMedications.isEmpty
                        ? const Center(child: Text('No medications found'))
                        : ListView(
                            children: [
                              ...uniqueMedications.values.map((med) {
                                return MedicationInfoCard(
                                  name: med['name'] ?? 'Unknown',
                                  dosage: med['dosage'] ?? 'N/A',
                                  quantity: med['quantity'] ?? 'N/A',
                                  modeOfIntake: med['mode_of_intake'] ?? 'N/A',
                                  mealTiming:
                                      med['mealTiming'] ?? 'No Requirement',
                                  intakeInstructions: '',
                                  imageUrl: '',
                                  onEdit: () => handleEdit(med),
                                  onDelete: () => handleDelete(
                                      med['medication_id'], med['name']),
                                );
                              }),
                              const SizedBox(height: 60),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
