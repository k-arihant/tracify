import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/app_usage_info.dart';

class UsageService {
  static const MethodChannel _channel = MethodChannel('com.tracify.usage/stats');

  Future<bool> checkPermission() async {
    try {
      return await _channel.invokeMethod('checkPermission');
    } on PlatformException {
      return false;
    }
  }

  Future<void> requestPermission() async {
    try {
      await _channel.invokeMethod('requestPermission');
    } on PlatformException catch (e) {
      debugPrint("Failed to request permission: '${e.message}'.");
    }
  }

  Future<List<AppUsageInfo>> getTodayUsage() async {
    try {
      final List<dynamic> rawStats = await _channel.invokeMethod('getUsageStats');
      
      if (rawStats.isEmpty) {
        // If no stats returned, check if we have permission. If not, request it.
        bool hasPermission = await checkPermission();
        if (!hasPermission) {
          await requestPermission();
        }
      }

      return rawStats.map((item) {
        final Map<dynamic, dynamic> map = item as Map<dynamic, dynamic>;
        final String pkg = map['packageName'] as String;
        final int usageMs = map['usageTime'] as int;
        
        // Convert ms to minutes
        final int minutes = usageMs ~/ (1000 * 60);
        
        return AppUsageInfo(
          packageName: pkg,
          appName: _getAppNameFromPackage(pkg),
          usageTimeInMinutes: minutes,
          appIcon: _getIconForApp(pkg),
        );
      }).where((info) => info.usageTimeInMinutes > 0).toList()
        ..sort((a, b) => b.usageTimeInMinutes.compareTo(a.usageTimeInMinutes));
    } on PlatformException catch (e) {
      debugPrint("Failed to get usage stats: '${e.message}'.");
      return [];
    }
  }

  String _getAppNameFromPackage(String packageName) {
    // Basic mapping for common apps, in a real app you'd use a native helper
    if (packageName.contains('instagram')) return 'Instagram';
    if (packageName.contains('whatsapp')) return 'WhatsApp';
    if (packageName.contains('facebook')) return 'Facebook';
    if (packageName.contains('youtube')) return 'YouTube';
    if (packageName.contains('chrome')) return 'Chrome';
    if (packageName.contains('launcher')) return 'One UI Home';
    
    // Fallback: capitalize the last part of package name
    return packageName.split('.').last.toUpperCase();
  }

  IconData _getIconForApp(String packageName) {
    if (packageName.contains('instagram')) return Icons.camera_alt_outlined;
    if (packageName.contains('whatsapp')) return Icons.chat_bubble_outline;
    if (packageName.contains('youtube')) return Icons.play_circle_outline;
    return Icons.apps_outlined;
  }
}
