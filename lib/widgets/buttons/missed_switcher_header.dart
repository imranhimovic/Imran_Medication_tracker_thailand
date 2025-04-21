import 'package:flutter/material.dart';

class MissedSwitcherHeader extends StatelessWidget {
  final bool isMedication;
  final VoidCallback onTapMedication;
  final VoidCallback onTapActivity;

  const MissedSwitcherHeader({
    super.key,
    required this.isMedication,
    required this.onTapMedication,
    required this.onTapActivity,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onTapMedication,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isMedication ? Color(0xFF4B3425) : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'Medications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isMedication ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: onTapActivity,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isMedication ? Colors.grey.shade300 : Color(0xFF4B3425),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'Activities',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isMedication ? Colors.black87 : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
