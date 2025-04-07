import 'package:flutter/material.dart';

class CustomMedicationFormCard extends StatefulWidget {
  final List<Map<String, dynamic>> formOptions; // List of {"label": ..., "imagePath": ...}
  final TextEditingController formController;
  final TextEditingController dosageController;

  const CustomMedicationFormCard({
    super.key,
    required this.formOptions,
    required this.formController,
    required this.dosageController,
  });

  @override
  State<CustomMedicationFormCard> createState() =>
      _CustomMedicationFormCardState();
}

class _CustomMedicationFormCardState extends State<CustomMedicationFormCard> {
  String selectedForm = '';
  String? selectedDosage;

  List<String> getDosageOptions(String form) {
    switch (form.toLowerCase()) {
      case 'tablet':
        return ['10 mg', '50 mg', '100 mg', '500 mg', '1000 mg'];
      case 'capsule':
        return ['100 mg', '200 mg', '250 mg', '500 mg', '1000 mg'];
      case 'syrup':
        return ['5 mL', '10 mL', '15 mL', '20 mL'];
      case 'injection':
        return ['1 mL', '2 mL', '5 mL', '10 mL'];
      case 'drops':
        return ['5 drops', '10 drops', '15 drops', '20 drops'];
      case 'cream/ointment':
        return ['0.50%', '1%', '2%', '5%'];
      case 'inhaler':
        return ['50 mcg/puff', '100 mcg/puff', '200 mcg/puff', '250 mcg/puff'];
      case 'suppository':
        return ['10 mg', '20 mg', '50 mg', '100 mg'];
      case 'patch':
        return ['5 mg/hour', '10 mg/hour', '20 mg/hour', '25 mg/hour', '5 mcg/hour', '10 mcg/hour', '25 mcg/hour'];
      default:
        return ['Custom dosage'];
    }
  }

  @override
  void initState() {
    super.initState();
    selectedForm = widget.formController.text;
    selectedDosage = widget.dosageController.text.isNotEmpty
        ? widget.dosageController.text
        : null;
  }

  @override
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 48) / 2; // Responsive width with spacing

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.formOptions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1, // Adjust if needed
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, index) {
              final form = widget.formOptions[index];
              final isSelected = selectedForm == form['label'];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedForm = form['label'];
                    selectedDosage = null;
                    widget.formController.text = form['label'];
                    widget.dosageController.clear();
                  });
                },
                child: Card(
                  elevation: 4,
                  color: isSelected ? Colors.blue.shade100 : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          form['imagePath'],
                          height: 60,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.broken_image, size: 60, color: Colors.grey);
                          },
                        ),
                        const SizedBox(height: 8),
                        Text(
                          form['label'],
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        if (selectedForm.isNotEmpty)
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Dosage',
              border: OutlineInputBorder(),
            ),
            value: selectedDosage,
            items: getDosageOptions(selectedForm)
                .map((value) => DropdownMenuItem(
              value: value,
              child: Text(value),
            ))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedDosage = value;
                widget.dosageController.text = value!;
              });
            },
            validator: (value) =>
            value == null || value.isEmpty ? 'Please enter dosage' : null,
          ),
      ],
    );
  }
}
