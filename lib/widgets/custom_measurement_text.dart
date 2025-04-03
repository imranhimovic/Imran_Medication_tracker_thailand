import 'package:flutter/material.dart';

class CustomMeasurementText extends StatelessWidget {
  final int value;
  final String label;

  const CustomMeasurementText({
    Key? key,
    required this.value,
    required this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$value ', // Big Number
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: label, // Small Label
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
