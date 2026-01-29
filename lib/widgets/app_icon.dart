import 'dart:convert';
import 'package:flutter/material.dart';

class AppIcon extends StatelessWidget {
  final String? base64Icon;
  final double size;

  const AppIcon({
    super.key,
    required this.base64Icon,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    if (base64Icon == null || base64Icon!.isEmpty) {
      return Icon(Icons.apps, size: size);
    }

    try {
      return Image.memory(
        base64Decode(base64Icon!),
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    } catch (_) {
      return Icon(Icons.apps, size: size);
    }
  }
}
