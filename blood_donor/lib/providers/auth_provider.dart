import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _userModel;
  String? _errorMessage;
  bool _isLoading = false;

  AuthStatus get status => _status;
  UserModel? get userModel => _userModel;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  User? get currentUser => _authService.currentUser;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      _status = AuthStatus.unauthenticated;
      _userModel = null;
    } else {
      _userModel = await _authService.getUserModel(user.uid);
      _status = AuthStatus.authenticated;
    }
    notifyListeners();
  }

  // ── Google Sign-In ──────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred == null) {
        _setLoading(false);
        return false;
      }
      // Check if new user
      final exists = await _authService.userExists(cred.user!.uid);
      if (!exists) {
        // Will be redirected to role selection
        _userModel = null;
      } else {
        _userModel = await _authService.getUserModel(cred.user!.uid);
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Email Register ──────────────────────────────────────────
  Future<bool> registerWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _authService.registerWithEmail(email: email, password: password);
      _userModel = null; // New user → role selection
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _setLoading(false);
      return false;
    }
  }

  // ── Email Login ─────────────────────────────────────────────
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final cred = await _authService.signInWithEmail(
          email: email, password: password);
      _userModel = await _authService.getUserModel(cred.user!.uid);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      _setLoading(false);
      return false;
    }
  }

  // ── Save Role ───────────────────────────────────────────────
  Future<void> saveUserRole({
    required String name,
    required String role,
  }) async {
    final user = _authService.currentUser;
    if (user == null) return;
    await _authService.saveUserToFirestore(
      uid: user.uid,
      name: name,
      email: user.email ?? '',
      role: role,
    );
    _userModel = await _authService.getUserModel(user.uid);
    notifyListeners();
  }
Future<void> refreshUserModel() async {
  final user = _authService.currentUser;
  if (user != null) {
    _userModel = await _authService.getUserModel(user.uid);
    notifyListeners();
  }
}
  // ── Sign Out ────────────────────────────────────────────────
  Future<void> signOut() async {
    await _authService.signOut();
    _userModel = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'email-already-in-use':
          return 'Email is already registered.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'invalid-email':
          return 'Invalid email address.';
        default:
          return e.message ?? 'An error occurred.';
      }
    }
    return e.toString();
  }
}