import '../models/risk_result.dart';

RiskResult runDecisionTree(Map app) {
  int score = 0;
  final List<String> reasons = [];

  bool camera = app["perm_camera"] == true;
  bool mic = app["perm_mic"] == true;
  bool sms = app["perm_sms"] == true;
  bool contacts = app["perm_contacts"] == true;
  bool internet = app["internet_access"] == true;
  bool overlay = app["perm_overlay"] == true;

  int fgMs = app["foreground_time_ms"] ?? 0;
  int fgMinutes = (fgMs / 60000).round();

  // 🌳 Decision Tree Rules (Simplified from training)
  if (camera && mic && internet) {
    score += 30;
    reasons.add("Uses camera, microphone and internet");
  }

  if (sms && internet) {
    score += 25;
    reasons.add("Can access SMS with internet");
  }

  if (contacts && internet) {
    score += 15;
    reasons.add("Can access contacts with internet");
  }

  if (overlay) {
    score += 20;
    reasons.add("Can draw over other apps");
  }

  if (fgMinutes < 2 && (camera || mic || sms)) {
    score += 10;
    reasons.add("Sensitive permissions with low visible usage");
  }

  // Clamp score
  if (score > 100) score = 100;

  // 🎯 Classification
  RiskLabel label;
  if (score >= 70) {
    label = RiskLabel.malicious;
  } else if (score >= 40) {
    label = RiskLabel.suspicious;
  } else {
    label = RiskLabel.safe;
  }

  return RiskResult(
    label: label,
    score: score,
    reasons: reasons,
  );
}
