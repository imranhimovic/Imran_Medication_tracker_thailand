import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomMedicationCard extends StatelessWidget {
  final String name;
  final int quantity;
  final String time;
  final String tagText;
  final String? imageUrl;
  final String modeOfIntake;
  final String dosage;

  const CustomMedicationCard({
    super.key,
    required this.name,
    required this.quantity,
    required this.time,
    this.tagText = "Before_Meal",
    this.imageUrl,
    required this.modeOfIntake,
    required this.dosage,
  });

  @override
  Widget build(BuildContext context) {
    // Parse and format the time
    final DateTime parsedTime = DateFormat('HH:mm:ss').parse(time);
    final String formattedTime = DateFormat('hh:mm a').format(parsedTime);

    // Determine if it's day or night
    final bool isDayTime = parsedTime.hour >= 6 && parsedTime.hour < 18;

    // Set background color for the time box based on day or night
    final Color timeBoxColor = isDayTime ? const Color(0xFFFDCB26) : const Color(0xFF9EC8F6);
    final IconData timeIcon = isDayTime ? Icons.wb_sunny : Icons.nights_stay;

    // Define styles for meal timing badges
    final Map<String, dynamic> mealTimingStyles = {
      "Before_Meal": {
        "color": const Color(0xFFFFF0EB),
        "bg": const Color(0xFFFE814B),
      },
      "After_Meal": {
        "color": const Color(0xFFFDCB26),
        "bg": const Color(0xFF6F5A07),
      },
      "During_Meal": {
        "color": const Color(0xFFEDEBFF),
        "bg": const Color(0xFFA18FFF),
      },
      "No_Requirement": {
        "color": const Color(0xFFE5EAD7),
        "bg": const Color(0xFF9BB068),
      },
    };

    // Fallback style for unknown meal timing
    final mealStyle = mealTimingStyles[tagText] ?? {
      "color": const Color(0xFFB8B8B8),
      "bg": const Color(0xFFEDEDED),
    };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF4B3425), // Brown background
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image Section (Left Half)
          Container(
            width: MediaQuery.of(context).size.width * 0.4, // 40% of the card width
            height: 140,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F3F1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imageUrl!),
                fit: BoxFit.cover,
              ),
            )
                : const Center(
              child: Icon(
                Icons.photo,
                size: 48,
                color: Color(0xFF4B3425),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Label Section (Right Half)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // First Row: Time and Medicine Name

                // Time Box with Icon
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: timeBoxColor, // Yellow for day, blue for night
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(timeIcon, size: 26, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height:4),
                Text(
                  name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,

                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),

                // Second Row: Dosage and Mode of Intake
                Row(
                  children: [
                    const Icon(Icons.medication, size: 16, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      '$quantity × $modeOfIntake',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Third Row: Tag Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mealStyle["bg"],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tagText.replaceAll("_Meal", " Meal"),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: mealStyle["color"],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}