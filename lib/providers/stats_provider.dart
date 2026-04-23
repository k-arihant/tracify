import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

enum StatsViewType { daily, weekly, monthly }

class StatsProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StatsViewType _currentView = StatsViewType.daily;
  bool _isLoading = false;

  List<double> _barChartData = [3.5, 4.2, 2.8, 5.1, 3.9, 4.5, 3.2];
  Map<String, double> _pieChartData = {
    'Social': 45.5,
    'Study': 25.0,
    'Entertainment': 20.5,
    'Others': 9.0,
  };
  double _insightPercentage = 12.5;
  bool _insightIsUp = false;

  StatsViewType get currentView => _currentView;
  bool get isLoading => _isLoading;
  List<double> get barChartData => _barChartData;
  Map<String, double> get pieChartData => _pieChartData;
  double get insightPercentage => _insightPercentage;
  bool get insightIsUp => _insightIsUp;

  StatsProvider() {
    fetchStats();
  }

  void setViewType(StatsViewType type) {
    _currentView = type;
    fetchStats();
  }

  Future<void> fetchStats() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final userId = _auth.currentUser?.uid;
      if (userId != null) {
        final now = DateTime.now();
        final startDate = now.subtract(const Duration(days: 30));
        
        final snapshot = await _db.collection('users').doc(userId)
            .collection('usage_sessions')
            .where('timestamp', isGreaterThanOrEqualTo: startDate)
            .get();
            
        if (snapshot.docs.isNotEmpty) {
           _processRealData(snapshot.docs);
        } else {
           _loadMockData();
        }
      } else {
         _loadMockData();
      }
    } catch (e) {
      print('Error fetching stats: $e');
      _loadMockData();
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void _loadMockData() {
     _insightPercentage = 15.0;
     _insightIsUp = false;

    switch (_currentView) {
      case StatsViewType.daily: 
        _barChartData = [3.5, 4.2, 2.8, 5.1, 3.9, 4.5, 3.2];
        break;
      case StatsViewType.weekly: 
        _barChartData = [25.0, 28.0, 22.0, 30.0];
        break;
      case StatsViewType.monthly: 
        _barChartData = [110.0, 125.0, 105.0];
        break;
    }
  }

  void _processRealData(List<QueryDocumentSnapshot> docs) {
    double totalThisPeriod = 0;
    double totalLastPeriod = 0;
    
    Map<String, double> categorySums = {};
    List<double> dailyBars = List.filled(7, 0.0);
    List<double> weeklyBars = List.filled(4, 0.0);
    
    final now = DateTime.now();
    
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final duration = (data['duration'] ?? 0).toDouble() / 3600.0; // convert to hours
      final category = data['category'] ?? 'Others';
      final timestamp = data['timestamp'];
      
      DateTime date;
      if (timestamp is Timestamp) {
        date = timestamp.toDate();
      } else if (timestamp is String) {
        date = DateTime.parse(timestamp);
      } else {
        continue;
      }
      
      final daysAgo = now.difference(date).inDays;
      final weeksAgo = daysAgo ~/ 7;
      
      if (daysAgo < 7) {
        totalThisPeriod += duration;
        dailyBars[6 - daysAgo] += duration;
        categorySums[category] = (categorySums[category] ?? 0) + duration;
      } else if (daysAgo < 14) {
        totalLastPeriod += duration;
      }

      if (weeksAgo < 4) {
         weeklyBars[3 - weeksAgo] += duration;
      }
    }
    
    if (totalLastPeriod > 0) {
      _insightPercentage = ((totalThisPeriod - totalLastPeriod) / totalLastPeriod * 100).abs();
      _insightIsUp = totalThisPeriod > totalLastPeriod;
    } else {
      _insightPercentage = 0.0;
      _insightIsUp = true;
    }
    
    if (_currentView == StatsViewType.daily) {
        _barChartData = dailyBars;
    } else if (_currentView == StatsViewType.weekly) {
        _barChartData = weeklyBars;
    } else {
        _barChartData = [totalThisPeriod * 4, totalThisPeriod * 3.8, totalThisPeriod * 4.2]; // Mock monthly
    }

    _pieChartData = categorySums.isNotEmpty ? categorySums : {
      'Social': 45.5,
      'Study': 25.0,
      'Entertainment': 20.5,
      'Others': 9.0,
    };
  }
}
