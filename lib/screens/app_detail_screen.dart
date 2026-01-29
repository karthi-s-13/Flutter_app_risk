import 'package:flutter/material.dart';

import '../ml/decision_tree.dart';
import '../models/risk_result.dart';
import '../utils/behavior_analyzer.dart';
import '../widgets/app_icon.dart';

enum PermissionSeverity { low, medium, high }

class AppDetailScreen extends StatelessWidget {
  final Map app;

  const AppDetailScreen({
    super.key,
    required this.app,
  });

  // ===============================
  // Risk helpers
  // ===============================
  String _riskLabelText(RiskLabel label) {
    switch (label) {
      case RiskLabel.malicious:
        return "High Risk Behavior Detected";
      case RiskLabel.suspicious:
        return "Moderate Risk Behavior";
      default:
        return "Low Risk Behavior";
    }
  }

  Color _riskColor(RiskLabel label) {
    switch (label) {
      case RiskLabel.malicious:
        return Colors.red;
      case RiskLabel.suspicious:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  // ===============================
  // Permission chip
  // ===============================
  Widget _permissionChip({
    required String label,
    required IconData icon,
    required PermissionSeverity severity,
  }) {
    Color bgColor;
    switch (severity) {
      case PermissionSeverity.high:
        bgColor = Colors.red;
        break;
      case PermissionSeverity.medium:
        bgColor = Colors.orange;
        break;
      default:
        bgColor = Colors.green;
    }

    return Chip(
      avatar: Icon(icon, size: 16, color: Colors.white),
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: bgColor,
    );
  }

  // ===============================
  // Behavior mini chart
  // ===============================
  Widget _behaviorMiniChart() {
    int fg = app["foreground_exec"] ?? 0;
    int bg = app["bg_execution"] ?? 0;
    int writes = app["file_write_count"] ?? 0;

    int maxVal = [fg, bg, writes]
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, 999);

    double scale(int v) => (v / maxVal) * 60;

    Widget bar(String label, double height, Color color) {
      return Column(
        children: [
          Container(
            width: 18,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Recent App Behavior",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            bar("FG", scale(fg), Colors.blue),
            bar("BG", scale(bg), Colors.orange),
            bar("IO", scale(writes), Colors.red),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          "FG: Foreground • BG: Background • IO: File writes",
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = runDecisionTree(app);
    final behaviorSummary = analyzeBehavior(app);
    final color = _riskColor(result.label);

    return Scaffold(
      appBar: AppBar(
        title: const Text("App Analysis"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===============================
            // APP HEADER
            // ===============================
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.grey.shade800,
                  child: AppIcon(
                    base64Icon: app["app_icon"],
                    size: 36,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app["app_name"],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        app["package_name"] ?? "",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ===============================
            // RISK SUMMARY
            // ===============================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    result.label == RiskLabel.malicious
                        ? Icons.error_outline
                        : result.label == RiskLabel.suspicious
                            ? Icons.warning_amber_outlined
                            : Icons.check_circle_outline,
                    color: color,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _riskLabelText(result.label),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Risk Score: ${result.score}/100",
                        style: TextStyle(color: color),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ===============================
            // PERMISSIONS (SEVERITY COLORS)
            // ===============================
            const Text(
              "Sensitive Permissions",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (app["perm_camera"])
                  _permissionChip(
                    label: "Camera",
                    icon: Icons.camera_alt,
                    severity: PermissionSeverity.high,
                  ),
                if (app["perm_mic"])
                  _permissionChip(
                    label: "Microphone",
                    icon: Icons.mic,
                    severity: PermissionSeverity.high,
                  ),
                if (app["perm_sms"])
                  _permissionChip(
                    label: "SMS",
                    icon: Icons.sms,
                    severity: PermissionSeverity.high,
                  ),
                if (app["perm_overlay"])
                  _permissionChip(
                    label: "Overlay",
                    icon: Icons.layers,
                    severity: PermissionSeverity.high,
                  ),
                if (app["perm_location"])
                  _permissionChip(
                    label: "Location",
                    icon: Icons.location_on,
                    severity: PermissionSeverity.medium,
                  ),
                if (app["perm_contacts"])
                  _permissionChip(
                    label: "Contacts",
                    icon: Icons.contacts,
                    severity: PermissionSeverity.medium,
                  ),
                if (app["perm_storage"])
                  _permissionChip(
                    label: "Storage",
                    icon: Icons.folder,
                    severity: PermissionSeverity.low,
                  ),
                if (app["internet_access"])
                  _permissionChip(
                    label: "Internet",
                    icon: Icons.wifi,
                    severity: PermissionSeverity.low,
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // ===============================
            // BEHAVIOR MINI CHART
            // ===============================
            _behaviorMiniChart(),

            const SizedBox(height: 24),

            // ===============================
            // BEHAVIOR SUMMARY
            // ===============================
            const Text(
              "Runtime Behavior Summary",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              behaviorSummary,
              style: const TextStyle(color: Colors.blueAccent),
            ),

            const SizedBox(height: 24),

            // ===============================
            // ML EXPLANATION
            // ===============================
            const Text(
              "Behavioral Indicators",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (result.reasons.isNotEmpty)
              ...result.reasons.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.circle, size: 8, color: color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r)),
                    ],
                  ),
                ),
              )
            else
              const Text(
                "No high-risk behavioral indicators detected.",
                style: TextStyle(color: Colors.green),
              ),

            const SizedBox(height: 24),

            // ===============================
            // DISCLAIMER
            // ===============================
            const Text(
              "Note",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              "This assessment is based on observed permissions and runtime behavior. "
              "It does not confirm malicious intent or data misuse.",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}


