import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'screens/bios_screen.dart'; // Import the BIOS screen

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    cameras = [];
  }
  runApp(const StudentOS());
}

class StudentOS extends StatelessWidget {
  const StudentOS({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
      ),
      // CHANGE THIS LINE:
      home: const BiosScreen(), 
    );
  }
}