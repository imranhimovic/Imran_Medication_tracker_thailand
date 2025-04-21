import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MedicationInfoCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String quantity;
  final String modeOfIntake;
  final String mealTiming;
  final String? intakeInstructions;
  final String? imageUrl;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MedicationInfoCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.quantity,
    required this.modeOfIntake,
    required this.mealTiming,
    this.intakeInstructions,
    this.imageUrl,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasNetworkImage = imageUrl != null && imageUrl!.isNotEmpty;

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
    final mealStyle = mealTimingStyles[mealTiming] ??
        {
          "color": Colors.grey.shade300,
          "bg": Colors.grey.shade600,
        };

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0.5),
      padding: const EdgeInsets.all(12),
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
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasNetworkImage
                    ? Image.network(
                  imageUrl!,
                  width: 75,
                  height: 75,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: 100,
                  height: 100,
                  color: Colors.white, // Background color for the icon
                  child: const Icon(
                    Icons.photo,
                    size: 40,
                    color: Colors.brown, // Icon color
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Info Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Medication Name and Dosage
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align text and button
                      crossAxisAlignment: CrossAxisAlignment.center, // Vertically align items
                      children: [
                        // Text Section
                        Expanded(
                          child: Text(
                            '$name',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis, // Handle long text gracefully
                          ),
                        ),

                        // Edit Button
                        if (onEdit != null)
                          SizedBox(
                            height: 32,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onPressed: onEdit,
                              child: const Text(
                                "Edit",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),

                    // Mode of Intake
                    Text(
                      '$modeOfIntake $dosage',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),


                    const SizedBox(height: 10),

                    // Meal Timing Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align text and button
                      crossAxisAlignment: CrossAxisAlignment.center, // Vertically align items
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: mealStyle["bg"],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            mealTiming.replaceAll("_Meal", " Meal"),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: mealStyle["color"],
                            ),
                          ),
                        ),
                        SizedBox(width: 30),
                        // Delete Button
                        if (onDelete != null)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: SizedBox(
                              height: 32,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                onPressed: onDelete,
                                child: const Text(
                                  "Delete",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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



        ],
      ),
    );
  }
}