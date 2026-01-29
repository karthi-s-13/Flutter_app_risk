String analyzeBehavior(Map app) {
  final timeMs = app["foreground_time_ms"] ?? 0;
  final minutes = (timeMs / 60000).round();

  if (minutes == 0) {
    return "Rarely used but installed";
  } else if (minutes < 5) {
    return "Low usage detected";
  } else if (minutes > 120) {
    return "High foreground activity";
  } else {
    return "Normal usage";
  }
}
