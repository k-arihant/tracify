import 'package:cloud_firestore/cloud_firestore.dart';

class UsageSession {
  final String packageName;
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds;

  UsageSession({
    required this.packageName,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
  });

  Map<String, dynamic> toMap() {
    return {
      'packageName': packageName,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'durationSeconds': durationSeconds,
    };
  }

  factory UsageSession.fromMap(Map<String, dynamic> map) {
    return UsageSession(
      packageName: map['packageName'] ?? '',
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: (map['endTime'] as Timestamp).toDate(),
      durationSeconds: map['durationSeconds'] ?? 0,
    );
  }
}
