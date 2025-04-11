import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'custom_modals.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color borderColor;
  final Color? backgroundColor;

  const CustomCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.borderColor = const Color(0xFF0E1B42),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        border: Border.all(color: borderColor, width: 2.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }
}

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
  final String modeOfIntake;

  const CustomMedicationCard(
      {super.key,
      required this.name,
      required this.dosage,
      required this.time,
      this.tagText = "Before eat",
      this.imageUrl,
      this.backgroundColor,
      this.nameStyle,
      this.tagStyle,
      this.assetImage,
      required this.modeOfIntake});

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

    return CustomCard(
      backgroundColor: backgroundColor,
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
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  Text.rich(TextSpan(
                    text: '$dosage',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  )
                ),Text.rich(TextSpan(
                    text: ' $modeOfIntake',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: Colors.black,
                    ),
                  )
                  ),
                ]),
                const SizedBox(height: 6),
                  Row(children: [
                    Text(
                        formattedTime,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.normal,
                            color: Colors.black
                        )
                    ),
                  SizedBox(width: 10),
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
                          style: const TextStyle(
                            color: Color(0xFFFF8C00),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MedicationInfoCard extends StatelessWidget {
  final String name;
  final String dosage;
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

    return CustomCard(
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasNetworkImage
                    ? Image.network(
                        imageUrl!,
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
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '$name:',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        children: [
                          TextSpan(
                            text: ' $dosage',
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
                      'Mode: $modeOfIntake',
                      style: const TextStyle(fontSize: 14),
                    ),
                    if (intakeInstructions != null &&
                        intakeInstructions!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Instructions: $intakeInstructions',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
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
                            mealTiming,
                            style: const TextStyle(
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
          if (onEdit != null)
            Positioned(
              top: 0,
              right: 0,
              child: SizedBox(
                height: 32,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: onEdit,
                  child: const Text(
                    "Edit",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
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
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: onDelete,
                  child: const Text(
                    "Delete",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MissedMedicationCard extends StatelessWidget {
  final String name;
  final String dosage;
  final String time;
  final String tagText;
  final String mode;
  final int historyId;

  const MissedMedicationCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.time,
    required this.tagText,
    required this.mode,
    required this.historyId,
  });

  @override
  Widget build(BuildContext context) {
    String formattedTime;
    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      formattedTime = DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      formattedTime = time;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '$name:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: ' $dosage ($mode)',
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedTime,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline,
                          size: 14, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        tagText,
                        style: const TextStyle(
                          color: Colors.red,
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
    try {
      final parsed = DateFormat('HH:mm:ss').parse(time);
      formattedTime = DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      formattedTime = time;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.medication, size: 50, color: Colors.blueAccent),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: '$name:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    children: [
                      TextSpan(
                        text: ' $dosage',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedTime,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 4),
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
                      Flexible(
                        child: Text(
                          '$mode • $tagText',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFFF8C00),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (onTaken != null)
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: onTaken,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text(
                  'Taken',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CustomActivityCard extends StatelessWidget {
  final String activityType; // "Blood Pressure" or "Blood Sugar"
  final DateTime scheduledDateTime;

  const CustomActivityCard({
    super.key,
    required this.activityType,
    required this.scheduledDateTime,
  });

  String getFormattedTime() {
    return DateFormat('hh:mm a').format(scheduledDateTime);
  }

  String getImageAssetPath() {
    return activityType.toLowerCase().contains('pressure')
        ? 'assets/images/default_blood_pressure.png'
        : 'assets/images/default_blood_sugar.png';
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            getImageAssetPath(),
            width: 65,
            height: 65,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activityType == 'Blood Sugar Level'
                      ? 'Blood Sugar'
                      : activityType,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  getFormattedTime(), // shows e.g., "07:38 PM"
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MissedActivityCard extends StatelessWidget {
  final String activityType;
  final String time; // format: "HH:mm:ss"
  final String date; // format: "yyyy-MM-dd"
  final int historyId;
  final VoidCallback? onPerformed;

  const MissedActivityCard({
    super.key,
    required this.activityType,
    required this.time,
    required this.date,
    required this.historyId,
    this.onPerformed,
  });

  DateTime get scheduledDateTime {
    try {
      return DateTime.parse('$date $time');
    } catch (_) {
      return DateTime.now();
    }
  }

  String getFormattedTime() {
    return DateFormat('hh:mm a').format(scheduledDateTime);
  }

  String getImageAssetPath() {
    return activityType.toLowerCase().contains('pressure')
        ? 'assets/images/default_blood_pressure.png'
        : 'assets/images/default_blood_sugar.png';
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🟦 Image
          Image.asset(
            getImageAssetPath(),
            width: 55,
            height: 55,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: 16),

          // 🟨 Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activityType == 'Blood Sugar Level'
                      ? 'Blood Sugar'
                      : activityType,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  getFormattedTime(),
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),

          // 🟩 "Done" Button (Always shown)
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (context) {
                    if (activityType.toLowerCase().contains('pressure')) {
                      return BloodPressureModalContent(historyId: historyId);
                    } else {
                      return BloodSugarModalContent(historyId: historyId);
                    }
                  },
                );
              },
// do nothing if null
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
