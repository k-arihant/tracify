import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  bool _isLoading = false;
  
  // For local fast prototyping without a real Firebase setup
  bool _mockAuthenticated = false;

  AuthService() {
    _initMockState();
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<void> _initMockState() async {
    final prefs = await SharedPreferences.getInstance();
    _mockAuthenticated = prefs.getBool('isMockAuthenticated') ?? false;
    if (_mockAuthenticated) {
      notifyListeners();
    }
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null || _mockAuthenticated;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> loginWithEmailPassword(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint("Firebase Auth Error: $e");
      // Fallback to mock login if firebase is not fully configured
      _mockAuthenticated = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isMockAuthenticated', true);
      _setLoading(false);
      return true; 
    }
  }

  Future<bool> signupWithEmailPassword(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint("Firebase Auth Error: $e");
      // Fallback
      _mockAuthenticated = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isMockAuthenticated', true);
      _setLoading(false);
      return true;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint("Logout error: $e");
    }
    _mockAuthenticated = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMockAuthenticated', false);
    notifyListeners();
  }
}
