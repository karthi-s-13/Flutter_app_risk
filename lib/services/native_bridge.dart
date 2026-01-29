import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _channel =
      MethodChannel('com.app_risk/native');

  static Future<List<dynamic>> scanInstalledApps() async {
    final List<dynamic> apps =
        await _channel.invokeMethod('scanInstalledApps');
    return apps;
  }
}
