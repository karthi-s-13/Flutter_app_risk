enum RiskLabel { safe, suspicious, malicious }

class RiskResult {
  final RiskLabel label;
  final int score;
  final List<String> reasons;

  RiskResult({
    required this.label,
    required this.score,
    required this.reasons,
  });
}
