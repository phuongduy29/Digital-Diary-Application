import 'dart:async';
import 'package:memorygarden/models/user_model.dart';
import 'package:memorygarden/services/api_service.dart';

class AuthService {
  final ApiService _apiService;
  final StreamController<UserModel?> _authStateController = StreamController<UserModel?>.broadcast();

  String? _authToken;
  UserModel? _currentUser;
  String? get authToken => _authToken;

  AuthService({required ApiService apiService}) : _apiService = apiService;

  // Get current user
  UserModel? get currentUser => _currentUser;

  // Stream of auth state changes
  Stream<UserModel?> get authStateChanges => _authStateController.stream;

  // Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // Gọi API register
      await _apiService.register({
        'username': displayName,
        'mail': email,
        'password': password,
        'fullname': displayName,
      });
      // Sau đó tự động login để lấy token và thông tin user
      return await signIn(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.login({
        'email': email,
        'password': password,
      });
      _authToken = response['token'];

      // Lấy profile từ API
      final profileData = await _apiService.getProfile(_authToken!);
      final user = UserModel.fromMap(profileData);

      _currentUser = user;
      _authStateController.add(user);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _authToken = null;
    _currentUser = null;
    _authStateController.add(null);
  }

  // Reset password (gửi email reset)
  Future<void> resetPassword(String email) async {
    try {
      await _apiService.forgotPassword(email);
    } catch (e) {
      rethrow;
    }
  }

  // Update user profile
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    if (_authToken == null) throw Exception('Not authenticated');

    try {
      final response = await _apiService.updateProfile({
        if (displayName != null) 'fullname': displayName,
        if (photoURL != null) 'avatar': photoURL,
      }, _authToken!);

      final updatedUser = UserModel(
        uid: response['id'].toString(),
        email: response['mail'] ?? response['email'],
        displayName: response['fullname'],
        photoURL: response['avatar'],
        createdAt: DateTime.parse(response['created_at']),
        lastLoginAt: DateTime.now(),
      );

      _currentUser = updatedUser;
      _authStateController.add(updatedUser);

      return updatedUser;
    } catch (e) {
      rethrow;
    }
  }

  // Get user profile
  Future<UserModel> getUserProfile() async {
    if (_authToken == null) throw Exception('Not authenticated');

    try {
      final response = await _apiService.getProfile(_authToken!);
      final user = UserModel.fromMap(response);

      _currentUser = user;
      _authStateController.add(user);

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    if (_authToken == null) throw Exception('Not authenticated');

    await _apiService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
      token: _authToken!,
    );
  }
}
