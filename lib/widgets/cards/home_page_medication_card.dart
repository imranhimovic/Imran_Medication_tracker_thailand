import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class CustomMedicationCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String time;
  final String tagText;
  final String? assetImage;
  final String? imageUrl;
  final String modeOfIntake;
  final Color? backgroundColor;

  const CustomMedicationCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.time,
    this.tagText = "Before Meal",
    this.imageUrl,
    this.backgroundColor,
    this.assetImage,
    required this.modeOfIntake,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime parsedTime = DateFormat('HH:mm:ss').parse(time);
    final bool isMorning = parsedTime.hour >= 6 && parsedTime.hour < 18;
    final String formattedTime = DateFormat('hh:mm a').format(parsedTime);

    final Color borderColor = isMorning ? Colors.orange.shade700 : Colors.indigo.shade700;
    final Color cardBgColor = isMorning ? Colors.yellow.shade100 : Colors.indigo.shade50;
    final IconData timeIcon = isMorning ? Icons.wb_sunny : Icons.nights_stay;

    final Map<String, dynamic> mealTimingStyles = {
      "Before Meal": {"color": Colors.orange, "icon": Icons.fastfood},
      "After Meal": {"color": Colors.green, "icon": Icons.check_circle},
      "During Meal": {"color": Colors.purple, "icon": Icons.restaurant},
    };
    final Color mealTimingColor = mealTimingStyles[tagText]?["color"] ?? Colors.grey;
    final IconData mealTimingIcon = mealTimingStyles[tagText]?["icon"] ?? Icons.info;

    final Map<String, IconData> modeOfIntakeIcons = {
      "Capsule": Icons.medication,
      "Syrup": Icons.local_drink,
      "Tablet": Icons.tablet,
      "Injection": Icons.medical_services,
      "Drops": Icons.water_drop,
      "Cream/Ointment": Icons.healing,
      "Inhaler": Icons.air,
      "Suppository": Icons.bubble_chart,
      "Patch": Icons.sticky_note_2,
    };
    final IconData modeIcon = modeOfIntakeIcons[modeOfIntake] ?? Icons.medication;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 30, left: 16, right: 16, bottom: 16),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
          color: backgroundColor ?? cardBgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(modeIcon, size: 36, color: borderColor),
              ),
              const SizedBox(width: 16),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Medication name
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Dosage and Mode
                    Text(
                      '$dosage (${modeOfIntake.toUpperCase()})',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Meal Timing
                    Row(
                      children: [
                        Icon(mealTimingIcon, color: mealTimingColor, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          tagText,
                          style: TextStyle(
                            fontSize: 16,
                            color: mealTimingColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Time Floating Above
        Positioned(
          top: 0,
          left: 32,
          right: 32,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(timeIcon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  formattedTime,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
