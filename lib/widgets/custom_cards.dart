import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomMedicationCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String time;
  final String tagText;
  final String? assetImage;
  final String? imageUrl;
  final Color? backgroundColor;
  final TextStyle? nameStyle;
  final TextStyle? tagStyle;

  const CustomMedicationCard({
    Key? key,
    required this.name,
    required this.dosage,
    required this.time,
    this.tagText = "Before eat",
    this.imageUrl,
    this.backgroundColor,
    this.nameStyle,
    this.tagStyle,
    this.assetImage
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool hasNetworkImage = imageUrl != null && imageUrl!.isNotEmpty;

    String formattedTime;
    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      formattedTime = DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      formattedTime = time;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        border: Border.all(color: const Color(0xFF0E1B42), width: 2.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? Image.network(
              imageUrl!,
              width: 75,
              height: 75,
              fit: BoxFit.cover,
            )
                : assetImage != null && assetImage!.isNotEmpty
                ? Image.asset(
              assetImage!,
              width: 75,
              height: 75,
              fit: BoxFit.cover,
            )
                : Image.asset(
              'assets/images/default_pill.png',
              width: 75,
              height: 75,
              fit: BoxFit.cover,
            ),

          ),
          const SizedBox(width: 18), // Fixed spacing between image and text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '$name:', // Name with colon, bolded
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    children: [
                      TextSpan(
                        text: ' $dosage', // Dosage is not bold
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formattedTime,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Color(0xFFFF8C00), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline,
                          size: 14, color: Color(0xFFFF8C00)),
                      const SizedBox(width: 4),
                      Text(
                        tagText,
                        style: tagStyle ??
                            const TextStyle(
                              color: Color(0xFFFF8C00),
                              fontSize: 12,
                            ),
                      ),
                    ],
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
