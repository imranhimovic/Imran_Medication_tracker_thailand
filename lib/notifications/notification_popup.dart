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
  // styling
  final Color textColor = const Color(0xFF4B3425);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayOfWeek = DateFormat('EEEE').format(now);
    final date = DateFormat('dd MMM yyyy').format(now);
    final time = DateFormat('hh:mm a').format(now);

    final List<dynamic> medications = widget.payload['medications'] ?? [];
    final List<dynamic> measurements = widget.payload['measurements'] ?? [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE5EAD7), // ← Set your desired background color here
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$dayOfWeek, $date',
                style: TextStyle(color: textColor, fontSize: 16),
              ),
              const SizedBox(height: 10),
              Text(
                '$time — Lists',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 20),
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
                          style: TextStyle(fontSize: 16, color: textColor),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              if (measurements.isNotEmpty)
                _buildCard(
                  title: 'Measurements',
                  child: Column(
                    children: measurements.map((meas) {
                      if (meas['type'] == 'blood_pressure') {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Blood Pressure (mmHg)',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: sysController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Sys (systolic)',
                                      labelStyle: TextStyle(color: textColor),
                                    ),
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: diaController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Dia (diastolic)',
                                      labelStyle: TextStyle(color: textColor),
                                    ),
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: pulseController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Pulse',
                                      labelStyle: TextStyle(color: textColor),
                                    ),
                                    style: TextStyle(color: textColor),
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
                            Text(
                              'Blood Sugar (mg/dL)',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            TextField(
                              controller: sugarController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Sugar Level',
                                labelStyle: TextStyle(color: textColor),
                                suffixText: 'mg/dL',
                                suffixStyle: TextStyle(color: textColor),
                              ),
                              style: TextStyle(color: textColor),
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
                  decoration: InputDecoration(
                    hintText: 'Write a note here...',
                    hintStyle: TextStyle(color: textColor.withOpacity(0.6)),
                    border: const OutlineInputBorder(),
                    labelStyle: TextStyle(color: textColor),
                  ),
                  style: TextStyle(color: textColor),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF32371F), // ← Custom button color
                  foregroundColor: Colors.white, // ← Text color
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                onPressed: () {
                  Navigator.of(context).pop({
                    'note': noteController.text,
                    'systolic': int.tryParse(sysController.text),
                    'diastolic': int.tryParse(diaController.text),
                    'pulse': int.tryParse(pulseController.text),
                    'sugar': int.tryParse(sugarController.text),
                  });
                },
                child: const Text(
                  'Done', // ← New button text
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4B3425),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
