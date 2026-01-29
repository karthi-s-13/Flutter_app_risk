class RiskyApp {
  final String name;
  final int riskScore;
  final String reason;

  RiskyApp({
    required this.name,
    required this.riskScore,
    required this.reason,
  });
}

final List<RiskyApp> dummyApps = [
  RiskyApp(
    name: "FlashlightX",
    riskScore: 92,
    reason: "Uses Camera + Mic + Internet",
  ),
  RiskyApp(
    name: "WeatherVault",
    riskScore: 65,
    reason: "Requests SMS permission",
  ),
  RiskyApp(
    name: "NotesSecure",
    riskScore: 15,
    reason: "Minimal permissions",
  ),
  RiskyApp(
    name: "ChatNow",
    riskScore: 80,
    reason: "Accesses Contacts + Location",
  ),
  RiskyApp(
    name: "GamePro",
    riskScore: 45,
    reason: "Requires Storage permission",
  ),
  
];
