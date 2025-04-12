import 'package:flutter/material.dart';

class Heading2 extends StatelessWidget {
  final String text;

  const Heading2({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }
}
