import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // You may need to add 'intl' to pubspec.yaml

class ForensicOverlay extends StatefulWidget {
  const ForensicOverlay({super.key});

  @override
  State<ForensicOverlay> createState() => _ForensicOverlayState();
}

class _ForensicOverlayState extends State<ForensicOverlay> {
  late Timer _timer;
  String _currentTime = "";

  @override
  void initState() {
    super.initState();
    // Update the clock every second
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.black54, // Semi-transparent background
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time, color: Colors.greenAccent, size: 16),
              const SizedBox(width: 8),
              Text(
                "TIMESTAMP: $_currentTime",
                style: const TextStyle(color: Colors.greenAccent, fontFamily: 'Courier', fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Text(
            "STATUS: SECURE FEED ACTIVE",
            style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontFamily: 'Courier'),
          ),
        ],
      ),
    );
  }
}