import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicationReminderPopup extends StatefulWidget {
  final Map<String, dynamic> payload;

  const MedicationReminderPopup({super.key, required this.payload});

  @override
  State<MedicationReminderPopup> createState() =>
      _MedicationReminderPopupState();
}

class _MedicationReminderPopupState extends State<MedicationReminderPopup> {
  final TextEditingController sysController = TextEditingController();
  final TextEditingController diaController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  final TextEditingController sugarController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayOfWeek = DateFormat('EEEE').format(now); // e.g., Monday
    final date = DateFormat('dd MMM yyyy').format(now); // e.g., 09 Apr 2025
    final time = DateFormat('hh:mm a').format(now);

    final List<dynamic> medications = widget.payload['medications'] ?? [];
    final List<dynamic> measurements = widget.payload['measurements'] ?? [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$dayOfWeek, $date',
                style: const TextStyle(color: Colors.grey, fontSize: 16)),

            const SizedBox(height: 10),
            Text('$time — Lists',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),

            const SizedBox(height: 20),

            /// Medications Card
            if (medications.isNotEmpty)
              _buildCard(
                title: 'Medications',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: medications.map((med) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '- ${med['name']} (${med['dosage']})',
                        style: const TextStyle(fontSize: 16),
                      ),
                    );
                  }).toList(),
                ),
              ),

            /// Measurements Card
            if (measurements.isNotEmpty)
              _buildCard(
                title: 'Measurements',
                child: Column(
                  children: measurements.map((meas) {
                    if (meas['type'] == 'blood_pressure') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Blood Pressure (mmHg)',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: sysController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                      labelText: 'Sys (systolic)'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: diaController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                      labelText: 'Dia (diastolic)'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: pulseController,
                                  keyboardType: TextInputType.number,
                                  decoration:
                                      const InputDecoration(labelText: 'Pulse'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    } else if (meas['type'] == 'blood_sugar') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          const Text('Blood Sugar (mg/dL)',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          TextField(
                            controller: sugarController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Sugar Level',
                              suffixText: 'mg/dL',
                            ),
                          ),
                        ],
                      );
                    } else {
                      return const SizedBox();
                    }
                  }).toList(),
                ),
              ),
            _buildCard(
              title: 'Note',
              child: TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Write a note here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop({
                  'note': noteController.text,
                  'systolic': int.tryParse(sysController.text),
                  'diastolic': int.tryParse(diaController.text),
                  'pulse': int.tryParse(pulseController.text),
                  'sugar': int.tryParse(sugarController.text),
                });
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
