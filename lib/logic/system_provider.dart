import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class SystemProvider extends ChangeNotifier {
  Future<Map<String, String>> fetchRealSystemData() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    
    Map<String, String> systemData = {
      "Device Model": "Generic PC",
      "Processor": "x86_64 Family",
      "System Name": "Windows Device",
      "OS Version": "Windows",
      "Memory": "Unknown",
      "Account": "User",
      "Kernel Security": "Enabled",
      "Firewall": "ACTIVE",
    };

    try {
      if (Platform.isWindows) {
        WindowsDeviceInfo winInfo = await deviceInfo.windowsInfo;
        
        // Correcting properties for WindowsDeviceInfo
        systemData["Device Model"] = winInfo.productName; 
        systemData["System Name"] = winInfo.computerName;
        systemData["OS Version"] = "Build ${winInfo.buildNumber}";
        
        // FIX: device_info_plus 10.1.0+ uses systemMemoryInMegabytes for Windows
        double gb = winInfo.systemMemoryInMegabytes / 1024;
        systemData["Memory"] = "${gb.toStringAsFixed(1)} GB RAM";
        
        systemData["Account"] = Platform.environment['USERNAME'] ?? "Authorized User";
      }
    } catch (e) {
      debugPrint("Error fetching system info: $e");
    }

    return systemData;
  }
}