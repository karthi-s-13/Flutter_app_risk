import 'dart:ffi';

import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
import 'dashboard_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    _startScan();
  }

  Future<void> _startScan() async {
    final apps = await NativeBridge.scanInstalledApps();
    debugPrint('Installed apps count: ${apps.length}');

    
    final scanTime = DateTime.now();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          installedApps: apps,
          lastScanTime: scanTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text("Scanning installed apps..."),
          ],
        ),
      ),
    );
  }
}
