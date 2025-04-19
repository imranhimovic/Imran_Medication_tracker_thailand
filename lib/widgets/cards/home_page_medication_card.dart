import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:marquee/marquee.dart';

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
    this.tagText = "Before_Meal",
    this.imageUrl,
    this.backgroundColor,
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
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F3F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(imageUrl!),
                fit: BoxFit.cover,
              ),
            )
                : const Icon(Icons.image, size: 74, color: Color(0xFF4B3425)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row for dosage and time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dosage,
                      style: const TextStyle(
                        fontSize: 18,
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
                            fontSize: 18,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textStyle = const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B3425),
                    );

                    final textSpan = TextSpan(text: name, style: textStyle);

                    final textPainter = TextPainter(
                      text: textSpan,
                      maxLines: 1,
                      textDirection: Directionality.of(context),
                    )..layout(maxWidth: constraints.maxWidth);

                    final isOverflowing = textPainter.didExceedMaxLines;

                    return isOverflowing
                        ? SizedBox(
                      height: 26,
                      width: constraints.maxWidth,
                      child: Marquee(
                        text: name,
                        style: textStyle,
                        scrollAxis: Axis.horizontal,
                        blankSpace: 40.0,
                        velocity: 25.0,
                        pauseAfterRound: Duration(seconds: 1),
                        startPadding: 10.0,
                        accelerationDuration: Duration(milliseconds: 600),
                        accelerationCurve: Curves.easeIn,
                        decelerationDuration: Duration(milliseconds: 600),
                        decelerationCurve: Curves.easeOut,
                      ),
                    )
                        : Text(
                      name,
                      style: textStyle,
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: mealStyle["bg"],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tagText.replaceAll("_", " "),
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
