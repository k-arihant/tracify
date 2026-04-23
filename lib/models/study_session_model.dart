import 'package:cloud_firestore/cloud_firestore.dart';

class StudySession {
  final DateTime date;
  final int studyMinutes;
  final int breakMinutes;
  final int cyclesCompleted;

  StudySession({
    required this.date,
    required this.studyMinutes,
    required this.breakMinutes,
    required this.cyclesCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'studyMinutes': studyMinutes,
      'breakMinutes': breakMinutes,
      'cyclesCompleted': cyclesCompleted,
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      date: (map['date'] as Timestamp).toDate(),
      studyMinutes: map['studyMinutes'] ?? 0,
      breakMinutes: map['breakMinutes'] ?? 0,
      cyclesCompleted: map['cyclesCompleted'] ?? 0,
    );
  }
}
