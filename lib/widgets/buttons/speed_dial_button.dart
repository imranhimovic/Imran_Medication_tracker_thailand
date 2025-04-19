import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class CustomSpeedDial extends StatelessWidget {
  final int elderlyId;
  final Future<void> Function() navigateToAddMedication;
  final Future<void> Function() navigateToAddActivity;
  final Future<void> Function() navigateToViewAllMedication;
  final Future<void> Function() navigateToPastHomePage;

  const CustomSpeedDial({
    super.key,
    required this.elderlyId,
    required this.navigateToAddMedication,
    required this.navigateToAddActivity,
    required this.navigateToViewAllMedication,
    required this.navigateToPastHomePage, // NEW
  });

  @override
  Widget build(BuildContext context) {
    return SpeedDial(
      icon: Icons.add,
      activeIcon: Icons.close,
      iconTheme: const IconThemeData(size: 36),
      backgroundColor: const Color(0xFF3D73FF),
      foregroundColor: Colors.white,
      elevation: 8,
      spacing: 18,
      spaceBetweenChildren: 18,
      buttonSize: const Size(80, 80), // Bigger main button
      childrenButtonSize: const Size(70, 70), // Bigger children buttons
      animationSpeed: 100,
      overlayColor: Colors.black,
      overlayOpacity: 0.4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      children: [
        SpeedDialChild(
          child: const Icon(Icons.medication, color: Colors.white, size: 30),
          label: 'Add Medication',
          labelStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          labelBackgroundColor: Colors.white,
          backgroundColor: Colors.green.shade600,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onTap: navigateToAddMedication,
        ),
        SpeedDialChild(
          child:
              const Icon(Icons.directions_run, color: Colors.white, size: 30),
          label: 'Add Activity',
          labelStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          labelBackgroundColor: Colors.white,
          backgroundColor: Colors.orange.shade700,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onTap: navigateToAddActivity,
        ),
        SpeedDialChild(
          child:
              const Icon(Icons.list_alt_rounded, color: Colors.white, size: 30),
          label: 'View Medications',
          labelStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          labelBackgroundColor: Colors.white,
          backgroundColor: Colors.indigo.shade600,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onTap: navigateToViewAllMedication,
        ),
        SpeedDialChild(
          child: const Icon(Icons.warning_amber_rounded,
              color: Colors.white, size: 30),
          label: 'Missed',
          labelStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          labelBackgroundColor: Colors.white,
          backgroundColor: Colors.red.shade600,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onTap: navigateToPastHomePage, // 👈 Callback you passed in
        ),
      ],
    );
  }
}
