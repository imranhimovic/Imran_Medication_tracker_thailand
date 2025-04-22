import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MissedMedicationForTodayCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String time;
  final String tagText;
  final String mode;
  final int historyId;
  final VoidCallback? onTaken;

  const MissedMedicationForTodayCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.time,
    required this.tagText,
    required this.mode,
    required this.historyId,
    required this.onTaken,
  });

  @override
  Widget build(BuildContext context) {
    String formattedTime;
    IconData timeIcon;
    Color timeBoxColor;

    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      formattedTime = DateFormat('hh:mm a').format(parsed);

      // Determine if it's day or night
      final isDayTime = parsed.hour >= 6 && parsed.hour < 18;
      timeBoxColor = isDayTime ? const Color(0xFFFDCB26) : const Color(0xFF9EC8F6);
      timeIcon = isDayTime ? Icons.wb_sunny : Icons.nights_stay;
    } catch (_) {
      formattedTime = time;
      timeBoxColor = Colors.grey;
      timeIcon = Icons.access_time;
    }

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
    final mealStyle = mealTimingStyles[tagText] ??
        {
          "color": Colors.grey.shade300,
          "bg": Colors.grey.shade600,
        };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0.5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF4B3425), // Brown background
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Section
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.grey.shade300,
        ),
        width: 105,
        height: 125,
         // Background color for the icon
        child: const Icon(
          Icons.photo,
          size: 40,
          color: Colors.grey, // Icon color
        ),
      ),

          const SizedBox(width: 10),

          // Info Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Medication Name and Dosage
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,

                  children: [
                    // Name Text
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10), // Add spacing between name and dosage

                    // Dosage Text
                    Text(
                      dosage,

                      style: const TextStyle(
                        fontSize: 10, // Slightly smaller font size
                        fontWeight: FontWeight.normal,

                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),




      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align badge and button
        crossAxisAlignment: CrossAxisAlignment.center, // Vertically align items
        children: [
          // Meal Timing Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: mealStyle["bg"], // Dynamic background color
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${tagText.replaceAll("_Meal", " Meal")}', // Replace underscores for readability
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: mealStyle["color"], // Dynamic text color
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // "Taken" Button
          if (onTaken != null)
            ElevatedButton(
              onPressed: onTaken,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              child: const Text(
                'Taken',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black,
                ),
              ),
            ),
        ],
      ),


          const SizedBox(width: 12),


        ],
      ),
    ),]));
  }
}