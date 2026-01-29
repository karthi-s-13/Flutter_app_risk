import 'package:flutter/material.dart';

import '../ml/decision_tree.dart';
import '../models/risk_result.dart';
import '../widgets/app_icon.dart';
import 'app_detail_screen.dart';
import 'loading_screen.dart';

class DashboardScreen extends StatelessWidget {
  final List<dynamic> installedApps;
  final DateTime lastScanTime;

  const DashboardScreen({
    super.key,
    required this.installedApps,
    required this.lastScanTime,
  });

  // ===============================
  // Overall device risk
  // ===============================
  int _calculateOverallRisk() {
    if (installedApps.isEmpty) return 0;
    int total = 0;
    for (var app in installedApps) {
      total += runDecisionTree(app).score;
    }
    return (total / installedApps.length).round();
  }

  // ===============================
  // Risk distribution
  // ===============================
  Map<RiskLabel, int> _calculateRiskDistribution() {
    final counts = {
      RiskLabel.safe: 0,
      RiskLabel.suspicious: 0,
      RiskLabel.malicious: 0,
    };

    for (var app in installedApps) {
      final label = runDecisionTree(app).label;
      counts[label] = counts[label]! + 1;
    }
    return counts;
  }

  // ===============================
  // Research-grade wording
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
  // Time formatting
  // ===============================
  String _formatScanTime() {
    final diff = DateTime.now().difference(lastScanTime);

    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} minutes ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";

    return "${lastScanTime.day}/${lastScanTime.month}/${lastScanTime.year}";
  }

  // ===============================
  // Risk distribution bar
  // ===============================
  Widget _riskDistributionBar(Map<RiskLabel, int> counts) {
    final total = counts.values.fold(0, (a, b) => a + b).clamp(1, 999);
    int pct(int v) => ((v / total) * 100).round().clamp(1, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Behavioral Risk Distribution",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          "Distribution of apps based on behavioral risk classification",
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Row(
            children: [
              if (counts[RiskLabel.safe]! > 0)
                Expanded(
                  flex: pct(counts[RiskLabel.safe]!),
                  child: Container(height: 14, color: Colors.green),
                ),
              if (counts[RiskLabel.suspicious]! > 0)
                Expanded(
                  flex: pct(counts[RiskLabel.suspicious]!),
                  child: Container(height: 14, color: Colors.orange),
                ),
              if (counts[RiskLabel.malicious]! > 0)
                Expanded(
                  flex: pct(counts[RiskLabel.malicious]!),
                  child: Container(height: 14, color: Colors.red),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        _legend("Low Risk Behavior", Colors.green, counts[RiskLabel.safe]!),
        _legend(
            "Moderate Risk Behavior", Colors.orange, counts[RiskLabel.suspicious]!),
        _legend(
            "High Risk Behavior", Colors.red, counts[RiskLabel.malicious]!),
      ],
    );
  }

  Widget _legend(String label, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(count.toString()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ===============================
    // Empty state
    // ===============================
    if (installedApps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("App Risk Dashboard")),
        body: const Center(
          child: Text(
            "No scan data available.\nTap scan to analyze installed apps.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final overallRisk = _calculateOverallRisk();
    final riskCounts = _calculateRiskDistribution();

    final appsSorted = [...installedApps];
    appsSorted.sort(
      (a, b) =>
          runDecisionTree(b).score.compareTo(runDecisionTree(a).score),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("App Risk Dashboard"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Re-scan",
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoadingScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===============================
            // OVERALL RISK
            // ===============================
            Center(
              child: Column(
                children: [
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 10,
                        color: overallRisk >= 70
                            ? Colors.red
                            : overallRisk >= 40
                                ? Colors.orange
                                : Colors.green,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        overallRisk.toString(),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Overall Device Risk Score",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Last scanned: ${_formatScanTime()}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ===============================
            // RISK DISTRIBUTION
            // ===============================
            _riskDistributionBar(riskCounts),

            const SizedBox(height: 32),

            // ===============================
            // APPS REQUIRING ATTENTION
            // ===============================
            const Text(
              "Apps Requiring Attention",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: appsSorted.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final app = appsSorted[index];
                  final result = runDecisionTree(app);
                  final color = _riskColor(result.label);

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AppDetailScreen(app: app),
                        ),
                      );
                    },
                    child: Container(
                      width: 190,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              AppIcon(
                                base64Icon: app["app_icon"],
                                size: 36,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  app["app_name"],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _riskLabelText(result.label),
                            style: TextStyle(color: color, fontSize: 13),
                          ),
                          Text(
                            "Risk Score: ${result.score}",
                            style: TextStyle(color: color),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 6),
            const Text(
              "Tap an app to view detailed behavioral analysis",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
