import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomMedicationCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String time;
  final String tagText;
  final String? imageUrl; // Local image path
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
    required this.modeOfIntake,
  });

  @override
  Widget build(BuildContext context) {
    // Parse and format the time
    final DateTime parsedTime = DateFormat('HH:mm:ss').parse(time);
    final bool isMorning = parsedTime.hour >= 6 && parsedTime.hour < 18;
    final String formattedTime = DateFormat('hh:mm a').format(parsedTime);

    // Colors based on time of day
    final Color borderColor = isMorning ? Colors.orange.shade700 : Colors.indigo.shade700;
    final Color cardBgColor = isMorning ? Colors.yellow.shade100 : Colors.indigo.shade50;
    final IconData timeIcon = isMorning ? Icons.wb_sunny : Icons.nights_stay;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main Card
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
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageUrl != null && imageUrl!.isNotEmpty
                    ? Image.file(
                  File(imageUrl!), // Display the local image
                  width: 75,
                  height: 75,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: 75,
                  height: 75,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 40, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 16),

              // Details Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Medication Name
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Dosage and Mode of Intake
                    Text(
                      '$dosage (${modeOfIntake.toUpperCase()})',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Meal Timing
                    Text(
                      tagText,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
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