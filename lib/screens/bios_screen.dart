import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class BiosScreen extends StatefulWidget {
  const BiosScreen({super.key});

  @override
  State<BiosScreen> createState() => _BiosScreenState();
}

class _BiosScreenState extends State<BiosScreen> {
  List<String> logs = [
    "BIOS Version 2.04.12... SUCCESS",
    "Checking Memory (RAM)... 16384MB OK",
    "Initializing I/O Controllers...",
    "Detecting Storage Devices... [NVMe SSD found]",
    "Loading StudentOS Kernel...",
  ];
  int _currentLine = 0;

  @override
  void initState() {
    super.initState();
    _bootSequence();
  }

  void _bootSequence() {
    Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (_currentLine < logs.length - 1) {
        setState(() => _currentLine++);
      } else {
        timer.cancel();
        // Move to Login after a short delay
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(_currentLine + 1, (index) => Text(
            logs[index],
            style: const TextStyle(color: Colors.greenAccent, fontFamily: 'Courier', fontSize: 18),
          )),
        ),
      ),
    );
  }
}