import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class LiveTimeText extends StatefulWidget {
  const LiveTimeText({super.key});

  @override
  State<LiveTimeText> createState() => _LiveTimeTextState();
}

class _LiveTimeTextState extends State<LiveTimeText> {
  late String timeString;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    final formatted = DateFormat('hh:mm a').format(now);
    setState(() => timeString = formatted);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      timeString,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
    );
  }
}
