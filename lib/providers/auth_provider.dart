import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart' as app_user;
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _firebaseUser;
  app_user.User? _user;
  bool _isLoading = false;

  User? get firebaseUser => _firebaseUser;
  app_user.User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null || _user?.id == 'demo-user-123';

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? firebaseUser) async {
    _firebaseUser = firebaseUser;
    if (firebaseUser != null) {
      _user = await _authService.getUserData(firebaseUser.uid);
    } else {
      _user = null;
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signInWithEmailAndPassword(email, password);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Demo login for testing purposes - creates a mock user without Firebase auth
  Future<void> demoSignIn() async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Create mock Firebase user
    _firebaseUser = null; // No real Firebase user for demo

    // Create demo user data
    _user = app_user.User(
      id: 'demo-user-123',
      email: 'demo@courtfinder.com',
      name: 'Demo User',
      courtsAdded: 5,
      reviewsPosted: 12,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.createUserWithEmailAndPassword(email, password, name);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    // Handle demo user logout
    if (_user?.id == 'demo-user-123') {
      _firebaseUser = null;
      _user = null;
      notifyListeners();
      return;
    }

    await _authService.signOut();
  }

  Future<void> updateUserData(app_user.User updatedUser) async {
    if (_user != null) {
      _user = updatedUser;
      await _authService.updateUserData(updatedUser);
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
  }) async {
    try {
      if (name != null && name != _firebaseUser?.displayName) {
        await _authService.updateDisplayName(name);
      }

      if (email != null && email != _firebaseUser?.email) {
        await _authService.updateEmail(email);
        if (_user != null) {
          _user = _user!.copyWith(email: email);
        }
      }

      if (_user != null) {
        await _authService.updateUserData(_user!);
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePassword(String newPassword) async {
    await _authService.updatePassword(newPassword);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> deleteAccount() async {
    await _authService.deleteAccount();
  }
}
