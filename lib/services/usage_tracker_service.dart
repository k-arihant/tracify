import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUsageInfo {
  final String packageName;
  final String appName;
  final int usageMinutes;
  final int usageSeconds;
  final int? limitMinutes;
  final int bonusMinutes; // For weekend boosting
  final Uint8List? iconBytes;

  AppUsageInfo({
    required this.packageName,
    required this.appName,
    required this.usageMinutes,
    this.usageSeconds = 0,
    this.limitMinutes,
    this.bonusMinutes = 0,
    this.iconBytes,
  });

  double get usagePercentage {
    if (limitMinutes == null || limitMinutes! <= 0) return 0.0;
    final effectiveLimitSeconds = (limitMinutes! + bonusMinutes) * 60;
    if (effectiveLimitSeconds <= 0) return 0.0;
    return (usageSeconds / effectiveLimitSeconds).clamp(0.0, 1.0);
  }
}

class UsageTrackerService extends ChangeNotifier with WidgetsBindingObserver {
  static const MethodChannel _channel = MethodChannel('com.tracify/usage_stats');

  bool _needsPermission = false;
  bool _needsAccessibilityPermission = false;
  int _totalUsageMinutes = 0;
  int _totalUsageSeconds = 0;
  int _dailyGoalMinutes = 240; // 4 hours mock goals
  
  int _timeBankMinutes = 0;
  int _addictionScore = 0;
  int _weekendBonusMinutes = 0;

  // Pomodoro State
  bool _isPomodoroActive = false;
  int _pomodoroSecondsLeft = 25 * 60;
  Timer? _pomodoroTimer;
  int _studyMinutes = 25;
  int _breakMinutes = 5;
  int _totalCycles = 1;
  int _currentCycle = 1;
  bool _isBreakPhase = false;

  List<AppUsageInfo> _appUsages = [];

  Timer? _refreshTimer;

  List<int> _hourlyUsage = List.filled(24, 0);

  // Historical Data
  List<double> _weeklyTotals = List.filled(7, 0.0); // Sun-Sat
  List<AppUsageInfo> _selectedHistoricalApps = [];
  int? _selectedHistoricalDayIndex; // 0=Sun, 6=Sat

  UsageTrackerService() {
    WidgetsBinding.instance.addObserver(this);
    initializeData();
    _startHeartbeat();
  }

  void _startHeartbeat() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        fetchLiveUsageStats();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pomodoroTimer?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkAccessibilityPermission();
      fetchLiveUsageStats();
    }
  }

  Future<void> initializeData() async {
    await _loadUserDataFromFirebase();
    await fetchLiveUsageStats();
    await checkAccessibilityPermission();
  }

  Future<void> _loadUserDataFromFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _timeBankMinutes = data['timeBank'] ?? 0;
        _addictionScore = data['addictionScore'] ?? 0;
        _weekendBonusMinutes = data['weekendBonus'] ?? 0;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    _dailyGoalMinutes = prefs.getInt('dailyGoalMinutes') ?? 240;
    notifyListeners();
  }

  Future<void> _syncToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'timeBank': _timeBankMinutes,
        'addictionScore': _addictionScore,
        'weekendBonus': _weekendBonusMinutes,
      }, SetOptions(merge: true));
    }
  }

  // Getters
  bool get needsPermission => _needsPermission;
  bool get needsAccessibilityPermission => _needsAccessibilityPermission;
  int get totalUsageMinutes => _totalUsageMinutes;
  List<int> get hourlyUsage => _hourlyUsage;
  List<double> get weeklyTotals => _weeklyTotals;
  List<AppUsageInfo> get selectedHistoricalApps => _selectedHistoricalApps;
  int? get selectedHistoricalDayIndex => _selectedHistoricalDayIndex;

  int get dailyGoalMinutes => _dailyGoalMinutes + _weekendBonusMinutes; // Includes dynamic weekend bonus
  int get timeBankMinutes => _timeBankMinutes;
  int get addictionScore => _addictionScore;
  int get weekendBonusMinutes => _weekendBonusMinutes;
  
  bool get isPomodoroActive => _isPomodoroActive;
  int get pomodoroSecondsLeft => _pomodoroSecondsLeft;
  bool get isBreakPhase => _isBreakPhase;
  int get currentCycle => _currentCycle;
  int get totalCycles => _totalCycles;
  int get studyMinutes => _studyMinutes;
  int get breakMinutes => _breakMinutes;
  
  List<AppUsageInfo> get allApps => _appUsages;

  List<AppUsageInfo> get topApps {
    final sorted = List<AppUsageInfo>.from(_appUsages)..sort((a, b) => b.usageMinutes.compareTo(a.usageMinutes));
    return sorted.take(3).toList();
  }

  // Time Bank & Addiction Logic
  int get potentialSavedTime {
    final saved = _dailyGoalMinutes - _totalUsageMinutes;
    return saved > 0 ? saved : 0;
  }

  List<Map<String, dynamic>> get savedTimePerApp {
    final List<Map<String, dynamic>> list = [];
    for (var app in _appUsages) {
      if (app.limitMinutes != null && app.limitMinutes! > 0) {
        final limit = app.limitMinutes!;
        if (app.usageMinutes < limit) {
          list.add({
            'appName': app.appName,
            'iconBytes': app.iconBytes,
            'savedMinutes': limit - app.usageMinutes,
          });
        }
      }
    }
    list.sort((a, b) => (b['savedMinutes'] as int).compareTo(a['savedMinutes'] as int));
    return list;
  }

  Future<void> claimSavedTime() async {
    final saved = potentialSavedTime;
    if (saved > 0) {
      _timeBankMinutes += saved;
      // Note: Ideally we'd reset a flag indicating today has been claimed. 
      // For demo purposes, we allow claiming whatever the diff is currently.
      await _syncToFirebase();
      notifyListeners();
    }
  }

  Future<void> spendTimeBankOnWeekend(int amount) async {
    final now = DateTime.now();
    final isWeekend = now.weekday == DateTime.saturday || now.weekday == DateTime.sunday;
    
    if (!isWeekend) {
      throw Exception("Time Bank can only be spent on weekends!");
    }
    
    if (_timeBankMinutes >= amount) {
      _timeBankMinutes -= amount;
      _weekendBonusMinutes += amount;
      await _syncToFirebase();
      notifyListeners();
    } else {
      throw Exception("Not enough time in your bank!");
    }
  }

  void _calculateAddictionScore() {
    int overLimitApps = 0;
    for (var app in _appUsages) {
      if (app.limitMinutes != null && app.usageMinutes > (app.limitMinutes! + _weekendBonusMinutes)) {
        overLimitApps++;
      }
    }
    
    double score = (_totalUsageMinutes / dailyGoalMinutes) * 50 + (overLimitApps * 10);
    _addictionScore = score.clamp(0, 100).toInt();
    _syncToFirebase();
    notifyListeners();
  }

  void setPomodoroSettings(int study, int breakTime, int cycles) {
    _studyMinutes = study;
    _breakMinutes = breakTime;
    _totalCycles = cycles;
    _currentCycle = 1;
    _isBreakPhase = false;
    _pomodoroSecondsLeft = study * 60;
    notifyListeners();
  }

  Future<void> startStudyMode() async {
    // Check for accessibility permission first
    final bool hasPermission = await _channel.invokeMethod('checkAccessibilityPermission');
    if (!hasPermission) {
      await _channel.invokeMethod('requestAccessibilityPermission');
      return;
    }

    _isPomodoroActive = true;
    _isBreakPhase = false;
    _currentCycle = 1;
    _pomodoroSecondsLeft = _studyMinutes * 60;
    _syncPomodoroToNative(true);
    _startPomodoroTimer();
    notifyListeners();
  }

  void _startPomodoroTimer() {
    _pomodoroTimer?.cancel();
    _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_pomodoroSecondsLeft > 0) {
        _pomodoroSecondsLeft--;
        notifyListeners();
      } else {
        _handlePhaseSwitch();
      }
    });
  }

  void _handlePhaseSwitch() {
    if (!_isBreakPhase) {
      _isBreakPhase = true;
      _pomodoroSecondsLeft = _breakMinutes * 60;
      _syncPomodoroToNative(false);
    } else {
      if (_currentCycle < _totalCycles) {
        _currentCycle++;
        _isBreakPhase = false;
        _pomodoroSecondsLeft = _studyMinutes * 60;
        _syncPomodoroToNative(true);
      } else {
        stopPomodoro();
      }
    }
    notifyListeners();
  }

  void stopPomodoro() {
    _isPomodoroActive = false;
    _isBreakPhase = false;
    _pomodoroTimer?.cancel();
    _syncPomodoroToNative(false);
    notifyListeners();
  }

  Future<void> togglePomodoro() async {
    if (_isPomodoroActive) {
      stopPomodoro();
    } else {
      await startStudyMode();
    }
  }

  Future<void> _syncPomodoroToNative(bool active) async {
    await _channel.invokeMethod('setPomodoroMode', active);
  }


  Future<void> requestUsagePermission() async {
    try {
      await _channel.invokeMethod('requestPermission');
    } catch (e) {
      debugPrint("Error requesting permission: $e");
    }
  }

  Future<void> checkAccessibilityPermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkAccessibilityPermission');
      _needsAccessibilityPermission = !hasPermission;
      notifyListeners();
    } catch (e) {
      debugPrint("Error checking accessibility permission: $e");
    }
  }

  Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } catch (e) {
      debugPrint("Error requesting accessibility permission: $e");
    }
  }

  Future<void> _syncLimitsWithNative() async {
    final Map<String, int> limitsMap = {};
    for (var app in _appUsages) {
      if (app.limitMinutes != null) {
        // App limit + weekend bonus applies seamlessly to the native blocker!
        // We multiply by 60 to send the limit in SECONDS as requested.
        limitsMap[app.packageName] = (app.limitMinutes! + _weekendBonusMinutes) * 60;
      }
    }
    try {
      await _channel.invokeMethod('syncLimits', limitsMap);
    } catch (e) {
      debugPrint("Error syncing limits: $e");
    }
  }

  Future<void> fetchLiveUsageStats() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkPermission');
      if (!hasPermission) {
        _needsPermission = true;
        notifyListeners();
        return;
      }

      _needsPermission = false;
      final Map<dynamic, dynamic>? data = await _channel.invokeMethod('getUsageStats');
      if (data != null) {
        _totalUsageSeconds = data['totalUsageSeconds'] ?? 0;
        _totalUsageMinutes = data['totalUsageMinutes'] as int;
        _hourlyUsage = List<int>.from(data['hourlyUsage'] ?? List.filled(24, 0));
        
        final prefs = await SharedPreferences.getInstance();

        final List<dynamic> appsList = data['apps'] as List<dynamic>;
        _appUsages = appsList.map((item) {
          final map = item as Map<dynamic, dynamic>;
          final pkg = map['packageName'] as String;
          
          final savedLimit = prefs.getInt('limit_$pkg');

          return AppUsageInfo(
            packageName: pkg,
            appName: map['appName'] as String,
            usageMinutes: map['usageMinutes'] as int,
            usageSeconds: map['usageSeconds'] as int,
            limitMinutes: savedLimit,
            bonusMinutes: _weekendBonusMinutes,
            iconBytes: map['iconBytes'] as Uint8List?,
          );
        }).toList();
        
        _calculateAddictionScore();
        _syncLimitsWithNative();
        
        // After loading today, load the rest of the week if not already loaded
        if (_weeklyTotals.every((e) => e == 0)) {
           _fetchWeeklyHistory();
        } else {
           // Just update today's total in the weekly chart
           int daysSinceSunday = DateTime.now().weekday % 7;
           _weeklyTotals[daysSinceSunday] = _totalUsageMinutes.toDouble();
        }
      }
      notifyListeners();
      
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        _needsPermission = true;
        notifyListeners();
      } else {
        debugPrint("Failed to get usage stats: '${e.message}'.");
      }
    }
  }

  Future<void> _fetchWeeklyHistory() async {
    int daysSinceSunday = DateTime.now().weekday % 7;
    
    // Create a new list to avoid concurrent modification issues during build
    List<double> newTotals = List.filled(7, 0.0);
    
    for (int i = 0; i <= daysSinceSunday; i++) {
      int daysAgo = daysSinceSunday - i; // daysAgo relative to today
      if (daysAgo == 0) {
        newTotals[i] = _totalUsageMinutes.toDouble();
      } else {
        try {
          final Map<dynamic, dynamic>? data = await _channel.invokeMethod('getUsageStats', daysAgo);
          if (data != null) {
            newTotals[i] = (data['totalUsageMinutes'] as int).toDouble();
          }
        } catch (e) {
          debugPrint("Failed to get historical stats for daysAgo $daysAgo: $e");
        }
      }
    }
    _weeklyTotals = newTotals;
    notifyListeners();
  }

  Future<void> fetchHistoricalDay(int index) async {
    // index is 0=Sun, 6=Sat
    int daysSinceSunday = DateTime.now().weekday % 7;
    int daysAgo = daysSinceSunday - index;
    
    _selectedHistoricalDayIndex = index;
    notifyListeners(); // Update UI to show loading or selection state
    
    if (daysAgo < 0) {
      _selectedHistoricalApps = []; // Future
      notifyListeners();
      return;
    }
    
    if (daysAgo == 0) {
      _selectedHistoricalApps = _appUsages; // Today
      notifyListeners();
      return;
    }
    
    try {
      final Map<dynamic, dynamic>? data = await _channel.invokeMethod('getUsageStats', daysAgo);
      if (data != null) {
        final List<dynamic> appsList = data['apps'] as List<dynamic>;
        _selectedHistoricalApps = appsList.map((item) {
          final map = item as Map<dynamic, dynamic>;
          return AppUsageInfo(
            packageName: map['packageName'] as String,
            appName: map['appName'] as String,
            usageMinutes: map['usageMinutes'] as int,
            usageSeconds: map['usageSeconds'] as int,
            iconBytes: map['iconBytes'] as Uint8List?,
          );
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Failed to fetch specific day: $e");
    }
  }
  
  Future<void> setAppLimit(String packageName, int limitMinutes) async {
    final index = _appUsages.indexWhere((app) => app.packageName == packageName);
    if (index != -1) {
      final current = _appUsages[index];
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('limit_$packageName', limitMinutes);

      _appUsages[index] = AppUsageInfo(
        packageName: current.packageName,
        appName: current.appName,
        usageMinutes: current.usageMinutes,
        usageSeconds: current.usageSeconds,
        limitMinutes: limitMinutes,
        bonusMinutes: _weekendBonusMinutes,
        iconBytes: current.iconBytes,
      );
      
      _calculateAddictionScore();
      await _syncLimitsWithNative(); // Ensure it's awaited for reliability
      notifyListeners();
    }
  }

  bool _isBedtimeActive = false;
  bool get isBedtimeActive => _isBedtimeActive;

  Future<void> toggleBedtimeMode(bool enabled) async {
    _isBedtimeActive = enabled;
    notifyListeners();
    // Sync with native preference
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isBedtimeActive', enabled);
    await _channel.invokeMethod('setBedtimeMode', enabled);
  }

  Future<void> updateDailyGoal(int minutes) async {
    _dailyGoalMinutes = minutes;
    _calculateAddictionScore();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyGoalMinutes', minutes);
    notifyListeners();
  }
}
