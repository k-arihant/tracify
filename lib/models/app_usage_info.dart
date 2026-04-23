import 'package:flutter/material.dart';

class AppUsageInfo {
  final String packageName;
  final String appName;
  final int usageTimeInMinutes;
  final IconData appIcon; // Mocking icons with standard Material Icons for now

  AppUsageInfo({
    required this.packageName,
    required this.appName,
    required this.usageTimeInMinutes,
    required this.appIcon,
  });
}
