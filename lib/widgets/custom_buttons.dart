import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class AddMedicationButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddMedicationButton({required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      right: 20,
      child: FloatingActionButton.extended(
        elevation: 0, // removes shadow
        onPressed: onPressed,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Medication',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF3D73FF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class ModalCloseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ModalCloseButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.close, color: Colors.white, size: 18),
      label: const Text(
        'Close',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: TextButton.styleFrom(
        backgroundColor: Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}

class CustomSpeedDial extends StatelessWidget {
  final int elderlyId;
  final Future<void> Function() navigateToAddMedication;
  final Future<void> Function() navigateToAddActivity;
  final Future<void> Function() navigateToViewAllMedication;

  const CustomSpeedDial({
    Key? key,
    required this.elderlyId,
    required this.navigateToAddMedication,
    required this.navigateToAddActivity,
    required this.navigateToViewAllMedication,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SpeedDial(
      child: Text(
        '+',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.blue,
      overlayColor: Colors.black,
      overlayOpacity: 0.5,
      elevation: 1,
      spacing: 12,
      spaceBetweenChildren: 10,
      children: [
        // Add Medication Button
        SpeedDialChild(
          child: const Icon(Icons.medication, color: Colors.white),
          label: 'Add Medication',
          backgroundColor: Colors.green,
          onTap: navigateToAddMedication,
        ),
        // Add Activity Button
        SpeedDialChild(
          child: const Icon(Icons.directions_run, color: Colors.white),
          label: 'Add Activity',
          backgroundColor: Colors.orange,
          onTap: navigateToAddActivity,
        ),
        // View All Medication Button
        SpeedDialChild(
          child: const Icon(Icons.list, color: Colors.white),
          label: 'View All Medication',
          backgroundColor: Colors.blueGrey,
          onTap: navigateToViewAllMedication,
        ),
      ],
    );
  }
}

class CustomPrimaryButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;

  const CustomPrimaryButton({
    super.key,
    required this.onPressed,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

class CustomCheckboxButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final String label;

  const CustomCheckboxButton({
    super.key,
    required this.isSelected,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.transparent,
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
