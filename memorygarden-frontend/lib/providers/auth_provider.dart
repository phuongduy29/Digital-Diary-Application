import 'package:flutter/material.dart';
// Đã loại bỏ hoàn toàn FirebaseAuth
import 'package:memorygarden/models/user_model.dart';
import 'package:memorygarden/services/auth_service.dart';
// Thêm import ApiService và http để khởi tạo AuthService
import 'package:memorygarden/services/api_service.dart';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  // Khởi tạo AuthService với ApiService, không dùng FirebaseAuth nữa
  final AuthService _authService = AuthService(
    apiService: ApiService(client: http.Client()),
  );

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  /// MỚI: expose authToken để DiaryProvider có thể inject
  String? get authToken => _authService.authToken;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _setLoading(true);
    try {
      // currentUser bây giờ là UserModel? do AuthService quản lý
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        _user = await _authService.getUserProfile();
      }
      _setError(null);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Sign up
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    try {
      _user = await _authService.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Sign in
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _user = await _authService.signIn(
        email: email,
        password: password,
      );
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _user = null;
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    _setLoading(true);
    try {
      await _authService.resetPassword(email);
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Update profile
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    _setLoading(true);
    try {
      _user = await _authService.updateProfile(
        displayName: displayName,
        photoURL: photoURL,
      );
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Change password
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
    String newPasswordConfirmation,
  ) async {
    _setLoading(true);
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );
      _setError(null);
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Listen to auth state changes
  Stream<UserModel?> get authStateChanges => _authService.authStateChanges;

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Validate current auth state
  bool validateAuthState() {
    if (!isAuthenticated) {
      _setError('User not authenticated');
      return false;
    }
    return true;
  }

  // Get user display name
  String get userDisplayName {
    return _user?.displayName ?? 'User';
  }

  // Get user email
  String get userEmail {
    return _user?.email ?? '';
  }

  // Get user photo URL
  String? get userPhotoURL {
    return _user?.photoURL;
  }

  // Get user ID
  String? get userId {
    return _user?.uid;
  }

  // Check if user profile is complete
  bool get isProfileComplete {
    return _user?.displayName != null && _user?.photoURL != null;
  }
}
