import 'package:flutter/material.dart';

class Heading1 extends StatelessWidget {
  final String text;

  const Heading1({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Color(0xFF4B3425),
      ),
    );
  }
}
