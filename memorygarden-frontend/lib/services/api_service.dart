import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class ApiService {
  final http.Client client;

  ApiService({required this.client});

  // Authentication methods
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await client.post(
      Uri.parse(ApiConstants.register),
      body: jsonEncode(data),
      headers: ApiConstants.headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> credentials) async {
    // Chỉ sửa ở đây: gửi 'mail' thay vì 'email' để khớp với cột trong bảng users
    final response = await client.post(
      Uri.parse(ApiConstants.login),
      body: jsonEncode({
        'mail': credentials['email'],
        'password': credentials['password'],
      }),
      headers: ApiConstants.headers,
    );
    return _handleResponse(response);
  }

  Future<void> forgotPassword(String email) async {
    final response = await client.post(
      Uri.parse(ApiConstants.forgotPassword),
      body: jsonEncode({'mail': email}),
      headers: ApiConstants.headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _handleResponse(response);
    }
  }

  Future<void> resetPassword(Map<String, dynamic> data) async {
    final payload = {
    'mail': data['email'] ?? data['mail'],
    'token': data['token'],
    'password': data['password'],
    'password_confirmation': data['password_confirmation'] ?? data['passwordConfirmation'],
  };
    // data map bây giờ phải có key 'mail' chứ không phải 'email'
    final response = await client.post(
      Uri.parse(ApiConstants.resetPassword),
      body: jsonEncode({
        'mail': data['email'] ?? data['mail'],
        'token': data['token'],
        'password': data['password'],
        'password_confirmation': data['password_confirmation'],
      }),
      headers: ApiConstants.headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _handleResponse(response);
    }
  }

  // Change password (authenticated)
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
    required String token,
  }) async {
    final response = await client.post(
      Uri.parse(ApiConstants.changePassword),
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      }),
      headers: ApiConstants.authHeaders(token),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _handleResponse(response);
    }
  }

  // Diary methods
  Future<List<dynamic>> getDiaries(String token) async {
    final response = await client.get(
      Uri.parse(ApiConstants.diaries),
      headers: ApiConstants.authHeaders(token),
    );
    print('DEBUG /api/diaries → ${response.body}');
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createDiary(
      Map<String, dynamic> data, String token) async {
    final response = await client.post(
      Uri.parse(ApiConstants.diaries),
      body: jsonEncode(data),
      headers: ApiConstants.authHeaders(token),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getDiaryDetail(String id, String token) async {
    final response = await client.get(
      Uri.parse(ApiConstants.diaryDetail(id)),
      headers: ApiConstants.authHeaders(token),
    );
    print('📦 DEBUG /api/diaries/$id → ${response.body}');
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateDiary(
      String id, Map<String, dynamic> data, String token) async {
    final response = await client.put(
      Uri.parse(ApiConstants.diaryDetail(id)),
      body: jsonEncode(data),
      headers: ApiConstants.authHeaders(token),
    );
    return _handleResponse(response);
  }

  Future<void> deleteDiary(String id, String token) async {
    final response = await client.delete(
      Uri.parse(ApiConstants.diaryDetail(id)),
      headers: ApiConstants.authHeaders(token),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _handleResponse(response);
    }
  }

// MỚI: lấy danh sách DiaryLog
  Future<List<dynamic>> getDiaryLogs(String id, String token) async {
    final response = await client.get(
      Uri.parse(ApiConstants.diaryLogs(id)),
      headers: ApiConstants.authHeaders(token),
    );
    return _handleResponse(response);
  }
  // Profile methods
  Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await client.get(
      Uri.parse(ApiConstants.profile),
      headers: ApiConstants.authHeaders(token),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> data, String token) async {
    final response = await client.put(
      Uri.parse(ApiConstants.profile),
      body: jsonEncode(data),
      headers: ApiConstants.authHeaders(token),
    );
    return _handleResponse(response);
  }

  // Helper method to handle responses
  dynamic _handleResponse(http.Response response) {
    final status = response.statusCode;
    final body = response.body;

    if (status >= 200 && status < 300) {
      // Successful response
      return jsonDecode(body);
    } else {
      // Attempt to parse error details
      String errorMessage = 'Request failed with status: $status';
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('message') && decoded['message'] is String) {
            errorMessage = decoded['message'];
          } else if (decoded.containsKey('errors') &&
              decoded['errors'] is Map<String, dynamic>) {
            final errorsMap = decoded['errors'] as Map<String, dynamic>;
            final allErrors = errorsMap.values
                .expand((e) =>
                    e is List ? e.cast<String>() : [e.toString()])
                .toList();
            errorMessage = allErrors.join(' ');
          }
        }
      } catch (_) {
        // If parsing fails, keep default message
      }
      throw Exception(errorMessage);
    }
  }
}
