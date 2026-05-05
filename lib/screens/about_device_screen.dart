import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../logic/system_provider.dart'; 
import '../widgets/camera_view.dart';
import '../widgets/calculator_widget.dart';
import 'file_manager_screen.dart';
import '../widgets/desktop_dashboard.dart';
import '../widgets/task_manager.dart';
import '../widgets/tetris_game.dart';

class AboutDeviceScreen extends StatefulWidget {
  final List<CameraDescription> availableCameras;
  const AboutDeviceScreen({super.key, required this.availableCameras});

  @override
  State<AboutDeviceScreen> createState() => _AboutDeviceScreenState();
}

class _AboutDeviceScreenState extends State<AboutDeviceScreen> {
  int _selectedIndex = 0;
  final SystemProvider _systemProvider = SystemProvider();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("StudentOS Desktop"),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Colors.black],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _buildCurrentScreen(),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1A1A2E),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_max_rounded), label: 'Desktop'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'System Info'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Forensic Cam'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Calculator'),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Files'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'Task Mgr'),
          BottomNavigationBarItem(icon: Icon(Icons.videogame_asset), label: 'Arcade'),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0: return const DesktopDashboard();
      case 1: return _buildSystemInfo(); 
      case 2: return CameraView(cameras: widget.availableCameras);
      case 3: return const CalculatorWidget();
      case 4: return const FileManagerScreen();
      case 5: return const TaskManagerWidget();
      case 6: return const TetrisGame();
      default: return const DesktopDashboard();
    }
  }

  Widget _buildSystemInfo() {
    return FutureBuilder<Map<String, String>>(
      future: _systemProvider.fetchRealSystemData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
        }

        final data = snapshot.data!;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "SYSTEM ARCHITECTURE",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _infoTile("Device Model", data["Device Model"]!, Icons.laptop),
                  _infoTile("Processor", data["Processor"]!, Icons.memory),
                  _infoTile("System Name", data["System Name"]!, Icons.badge),
                  _infoTile("OS Version", data["OS Version"]!, Icons.window),
                  _infoTile("Memory", data["Memory"]!, Icons.storage),
                  _infoTile("Account", data["Account"]!, Icons.person_pin),
                ],
              ),
              const SizedBox(height: 30),
              const Text("SECURITY PROTOCOLS", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
              const Divider(color: Colors.greenAccent),
              _accountTile("Primary Identity", data["Account"]!, Icons.person),
              _accountTile("Kernel Security", data["Kernel Security"]!, Icons.security),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield, color: Colors.greenAccent),
                    const SizedBox(width: 15),
                    Text(
                      "Status: ${data["Firewall"]}",
                      style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 18),
          const SizedBox(width: 15),
          Text("$label: ", style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}