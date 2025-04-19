import 'package:flutter/material.dart';

class Heading3 extends StatelessWidget {
  final String text;

  const Heading3({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Colors.black54,
      ),
    );
  }
}
