List<String> analyzePermissionRisk(Map app) {
  final List<String> reasons = [];

  bool camera = app["perm_camera"] == true;
  bool mic = app["perm_mic"] == true;
  bool sms = app["perm_sms"] == true;
  bool internet = app["internet_access"] == true;
  bool overlay = app["perm_overlay"] == true;

  if (camera && mic && internet) {
    reasons.add("Uses camera, microphone and internet together");
  }

  if (sms && internet) {
    reasons.add("Can send/read SMS with internet access");
  }

  if (overlay) {
    reasons.add("Can draw over other apps (overlay permission)");
  }

  if (camera && !internet) {
    reasons.add("Camera access detected");
  }

  if (mic && !internet) {
    reasons.add("Microphone access detected");
  }

  return reasons;
}
