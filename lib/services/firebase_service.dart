import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Save/Update User Profile
  Future<void> saveUserProfile(Map<String, dynamic> userData) async {
    if (currentUserId != null) {
      await _db.collection('users').doc(currentUserId).set(userData, SetOptions(merge: true));
    }
  }

  // Get User Profile
  Stream<DocumentSnapshot> getUserProfile() {
    return _db.collection('users').doc(currentUserId).snapshots();
  }

  // Save Usage Session
  Future<void> saveUsageSession(Map<String, dynamic> sessionData) async {
    if (currentUserId != null) {
      await _db.collection('users').doc(currentUserId).collection('usage_sessions').add(sessionData);
    }
  }

  // Get App Limits
  Stream<QuerySnapshot> getAppLimits() {
    return _db.collection('users').doc(currentUserId).collection('app_limits').snapshots();
  }

  // Save Study Session
  Future<void> saveStudySession(Map<String, dynamic> studyData) async {
    if (currentUserId != null) {
      await _db.collection('users').doc(currentUserId).collection('study_sessions').add(studyData);
    }
  }
}
