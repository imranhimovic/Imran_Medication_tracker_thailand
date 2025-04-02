import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../widgets/custom_cards.dart';
import '../medication/edit_medication_page.dart';

class ViewAllMedicationPage extends StatefulWidget {
  final int elderlyId;

  const ViewAllMedicationPage({Key? key, required this.elderlyId})
      : super(key: key);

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

  void handleEdit(dynamic med) {
    print('🧪 handleEdit() received med: $med');

    if (med == null || med['medication_id'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid medication data – no ID found')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMedicationPage(
          elderlyId: widget.elderlyId,
          medicationData: med,
        ),
      ),
    );
  }

  void handleDelete(dynamic medId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Delete tapped for medication ID $medId')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    : medications.isEmpty
                        ? const Center(child: Text('No medications found'))
                        : ListView(
                            children: [
                              ...medications.map((med) {
                                return MedicationInfoCard(
                                  name: med['name'] ?? 'Unknown',
                                  dosage: med['dosage'] ?? 'N/A',
                                  modeOfIntake: med['mode_of_intake'] ?? 'N/A',
                                  mealTiming:
                                      med['mealTiming'] ?? 'No Requirement',
                                  intakeInstructions: '',
                                  imageUrl: '',
                                  onEdit: () => handleEdit(med),
                                  onDelete: () =>
                                      handleDelete(med['medication_id']),
                                );
                              }).toList(),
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
