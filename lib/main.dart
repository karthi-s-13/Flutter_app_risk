import 'package:flutter/material.dart';
import 'screens/scan_screen.dart';

void main() {
  runApp(const RiskDashboardApp());
}

class RiskDashboardApp extends StatelessWidget {
  const RiskDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'App Risk Dashboard',
      theme: ThemeData.dark(),
      home: const ScanScreen(),
    );
  }
}
