import 'package:flutter/material.dart';
import '../services/usage_tracker_service.dart';

class UsageProvider extends ChangeNotifier {
  final UsageTrackerService _service = UsageTrackerService();
  List<Map<String, dynamic>> _stats = [];
  bool _hasPermission = false;

  List<Map<String, dynamic>> get stats => _stats;
  bool get hasPermission => _hasPermission;

  Future<void> refreshStats() async {
    _hasPermission = await _service.checkUsagePermission();
    if (_hasPermission) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      _stats = await _service.getUsageStats(start, now);
      notifyListeners();
    }
  }

  Future<void> requestPermission() async {
    await _service.requestUsagePermission();
    await refreshStats();
  }
}
