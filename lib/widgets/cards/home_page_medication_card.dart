import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:marquee/marquee.dart';

class CustomMedicationCard extends StatelessWidget {
  final String name;
  final int quantity;
  final String time;
  final String tagText;
  final String? imageUrl;
  final String modeOfIntake;
  final Color? backgroundColor;

  const CustomMedicationCard({
    super.key,
    required this.name,
    required this.quantity,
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

    final bool isDayTime = parsedTime.hour >= 6 && parsedTime.hour < 18;

    final Color timeBgColor = isDayTime ? const Color(0xFFFDCB26) : const Color(
        0xFF9EC8F6);
    final IconData timeIcon = isDayTime ? Icons.wb_sunny : Icons.nights_stay;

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

    final mealStyle = mealTimingStyles[tagText] ?? {
      "color": const Color(0xFFB8B8B8),
      "bg": const Color(0xFFEDEDED),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFF4B3425), width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Container(
                width: 100,
                height: constraints.maxWidth * 0.38,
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
                    : const Icon(
                    Icons.image, size: 76, color: Color(0xFF4B3425)),
              ),
              const SizedBox(width: 8),

              // Text Info Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time full width
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: timeBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(timeIcon, size: 16, color: const Color(
                              0xFF4B3425)),
                          const SizedBox(width: 3),
                          Text(
                            formattedTime,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B3425),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),

                    // Name with auto-scroll if needed
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const textStyle = TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B3425),
                        );
                        final textSpan = TextSpan(text: name, style: textStyle);
                        final textPainter = TextPainter(
                          text: textSpan,
                          maxLines: 1,
                          textDirection: Directionality.of(context),
                        )
                          ..layout(maxWidth: constraints.maxWidth);

                        final isOverflowing = textPainter.didExceedMaxLines;

                        return isOverflowing
                            ? SizedBox(
                          height: 16,
                          width: constraints.maxWidth,
                          child: Marquee(
                            text: name,
                            style: textStyle,
                            scrollAxis: Axis.horizontal,
                            blankSpace: 40.0,
                            velocity: 30.0,
                            pauseAfterRound: const Duration(seconds: 1),
                            startPadding: 10.0,
                            accelerationDuration: const Duration(
                                milliseconds: 600),
                            accelerationCurve: Curves.easeIn,
                            decelerationDuration: const Duration(
                                milliseconds: 600),
                            decelerationCurve: Curves.easeOut,
                          ),
                        )
                            : Text(name, style: textStyle);
                      },
                    ),
                    const SizedBox(height: 2),

                    // Dosage and Tag
                    Row(
                      children: [
                        const Icon(Icons.medication, size: 24,
                            color: Color(0xFF4B3425)),
                        const SizedBox(width: 6),
                        Text(
                          quantity.toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          modeOfIntake,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF4B3425),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Tag Text
                    Row(
                      children: [
                        SizedBox(width: 65,),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: mealStyle["bg"],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tagText.replaceAll("_Meal", " Meal"),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: mealStyle["color"],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }}
