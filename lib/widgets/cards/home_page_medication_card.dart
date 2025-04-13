import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    final String formattedTime = DateFormat('hh:mm a').format(parsedTime);

    final Map<String, dynamic> mealTimingStyles = {
      "Before_Meal": {
        "color": const Color(0xFFFE814B),
        "bg": const Color(0xFFFFF0EB),
      },
      "After_Meal": {
        "color": const Color(0xFF6F5A07),
        "bg": const Color(0xFFFDCB26),
      },
      "During_Meal": {
        "color": const Color(0xFFA18FFF),
        "bg": const Color(0xFFEDEBFF),
      },
      "No_Requirement": {
        "color": const Color(0xFF9BB068),
        "bg": const Color(0xFFE5EAD7),
      },
    };

    final mealStyle = mealTimingStyles[tagText] ?? {
      "color": const Color(0xFFB8B8B8),
      "bg": const Color(0xFFEDEDED),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF4B3425), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F3F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image, size: 32, color: Color(0xFF4B3425)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dosage,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4B3425),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 16, color: Color(0xFF4B3425)),
                        const SizedBox(width: 4),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B3425),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: mealStyle["bg"],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tagText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: mealStyle["color"],
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
