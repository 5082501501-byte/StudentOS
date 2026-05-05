import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

class TaskManagerWidget extends StatefulWidget {
  const TaskManagerWidget({super.key});

  @override
  State<TaskManagerWidget> createState() => _TaskManagerWidgetState();
}

class _TaskManagerWidgetState extends State<TaskManagerWidget> {
  late Timer _timer;
  double cpuUsage = 0.0;
  String ramUsageDisplay = "Loading...";
  double ramProgress = 0.0;

  // Growable list for history tracking
  List<double> cpuHistory = List<double>.from(List.filled(20, 0.0));

  @override
  void initState() {
    super.initState();
    // Poll every 2 seconds for real system data
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchRealData();
    });
  }

  Future<void> _fetchRealData() async {
    double newCpu = 0.0;
    String newRamDisplay = "Unavailable";
    double newRamProgress = 0.0;

    if (Platform.isWindows) {
      try {
        // 1. FETCH REAL CPU USAGE
        var cpuResult = await Process.run('wmic', ['cpu', 'get', 'loadpercentage']);
        if (cpuResult.exitCode == 0) {
          String output = cpuResult.stdout.toString().replaceAll(RegExp(r'[^0-9]'), '');
          if (output.isNotEmpty) {
            newCpu = double.parse(output);
          }
        }

        // 2. FETCH REAL RAM INFO (Total Physical Memory in bytes)
        var ramResult = await Process.run('wmic', ['computerSystem', 'get', 'totalPhysicalMemory']);
        if (ramResult.exitCode == 0) {
          String output = ramResult.stdout.toString().replaceAll(RegExp(r'[^0-9]'), '');
          if (output.isNotEmpty) {
            int bytes = int.parse(output);
            // Convert bytes to GB: bytes / 1024^3
            double totalGb = bytes / (1024 * 1024 * 1024);
            newRamDisplay = "${totalGb.toStringAsFixed(1)} GB Total RAM";
            
            // Adjust the bar based on a standard 16GB Vivobook capacity
            newRamProgress = totalGb / 16.0;
          }
        }
      } catch (e) {
        debugPrint("Hardware fetch error: $e");
      }
    }

    if (mounted) {
      setState(() {
        cpuUsage = newCpu;
        ramUsageDisplay = newRamDisplay;
        ramProgress = newRamProgress;

        // Manage history list
        cpuHistory.removeAt(0);
        cpuHistory.add(cpuUsage);
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Kernel Process Monitor",
              style: TextStyle(
                fontSize: 22, 
                fontWeight: FontWeight.bold, 
                color: Colors.orangeAccent
              )
            ),
            const SizedBox(height: 20),
            
            _buildStatTile("CPU Load", "${cpuUsage.toStringAsFixed(1)}%", cpuUsage / 100, Colors.orange),
            const SizedBox(height: 15),
            _buildStatTile("Physical Memory", ramUsageDisplay, ramProgress, Colors.blue),
            
            const SizedBox(height: 30),
            const Text("Active Threads", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const Divider(color: Colors.grey),
            
            // Static simulated process items
            _processItem("System Kernel", "Running", "0.1%"),
            _processItem("StudentOS Shell", "Active", "${(cpuUsage * 0.4).toStringAsFixed(1)}%"),
            _processItem("Forensic Driver", "Idle", "0.0%"),
            _processItem("Desktop Window Manager", "Active", "2.4%"),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(String label, String value, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: Colors.white10,
          color: color,
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _processItem(String name, String status, String usage) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.settings_input_component, size: 16, color: Colors.grey),
      title: Text(name, style: const TextStyle(fontSize: 14, color: Colors.white)),
      trailing: Text(usage, style: const TextStyle(fontFamily: 'Courier', color: Colors.orangeAccent)),
    );
  }
}