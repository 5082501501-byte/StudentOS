import 'package:flutter/material.dart';
import 'about_device_screen.dart'; 
import '../main.dart'; // <--- 1. Import main to access the global 'cameras' list

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController passController = TextEditingController();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueGrey, Colors.black], 
            begin: Alignment.topLeft
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
              const SizedBox(height: 20),
              const Text("Welcome, Admin", style: TextStyle(fontSize: 24, color: Colors.white)),
              const SizedBox(height: 10),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Enter Password", 
                    hintText: "Try '1234'",
                    labelStyle: TextStyle(color: Colors.white),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                onPressed: () {
                  // Security Check
                  if (passController.text == "1234") {
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(
                        // 2. Pass the global 'cameras' variable here instead of []
                        builder: (context) => AboutDeviceScreen(availableCameras: cameras)
                      )
                    );
                  } else {
                    // Feedback for wrong password
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Access Denied: Invalid Credentials"), backgroundColor: Colors.red),
                    );
                  }
                },
                child: const Text("Login", style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      ),
    );
  }
}