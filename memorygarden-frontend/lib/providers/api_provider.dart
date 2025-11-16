import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/api_constants.dart';
import 'package:http/http.dart' as http;

class ApiProvider with ChangeNotifier {
  final ApiService _apiService = ApiService(client: http.Client());
  String? _authToken;

  // Authentication methods
  Future<void> register(String email, String password, String name) async {
    try {
      await _apiService.register({
        'email': email,
        'password': password,
        'name': name,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await _apiService.login({
        'email': email,
        'password': password,
      });
      _authToken = response['token'];
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _apiService.forgotPassword(email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String token, String email, String password, String passwordConfirmation) async {
    try {
      await _apiService.resetPassword({
        'token': token,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Token management
  String? get authToken => _authToken;

  void clearAuth() {
    _authToken = null;
    notifyListeners();
  }

  // Diary methods
  Future<List<dynamic>> getDiaries() async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.getDiaries(_authToken!);
  }

  Future<Map<String, dynamic>> createDiary(String title, String content, String emotion) async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.createDiary({
      'title': title,
      'content': content,
      'emotion': emotion,
    }, _authToken!);
  }

  Future<Map<String, dynamic>> getDiaryDetail(String id) async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.getDiaryDetail(id, _authToken!);
  }

  Future<Map<String, dynamic>> updateDiary(String id, String title, String content, String emotion) async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.updateDiary(id, {
      'title': title,
      'content': content,
      'emotion': emotion,
    }, _authToken!);
  }

  Future<void> deleteDiary(String id) async {
    if (_authToken == null) throw Exception('Not authenticated');
    await _apiService.deleteDiary(id, _authToken!);
  }

  // Profile methods
  Future<Map<String, dynamic>> getProfile() async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.getProfile(_authToken!);
  }

  Future<Map<String, dynamic>> updateProfile(String name, String? avatar) async {
    if (_authToken == null) throw Exception('Not authenticated');
    return await _apiService.updateProfile({
      'name': name,
      if (avatar != null) 'avatar': avatar,
    }, _authToken!);
  }
}
