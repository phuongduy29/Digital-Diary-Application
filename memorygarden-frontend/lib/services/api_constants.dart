class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Authentication endpoints
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String forgotPassword = '$baseUrl/password/email';
  static const String resetPassword = '$baseUrl/password/reset';
  // MỚI: Change password (authenticated)
  static const String changePassword = '$baseUrl/password/change';

  // Diary endpoints
  static const String diaries = '$baseUrl/diaries';
  static String diaryDetail(String id) => '$baseUrl/diaries/$id';
 // MỚI: lấy lịch sử chỉnh sửa nhật ký
  static String diaryLogs(String id) => '$baseUrl/diaries/$id/logs';

  // Profile endpoints
  static const String profile = '$baseUrl/profile';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> authHeaders(String token) {
    return {
      ...headers,
      'Authorization': 'Bearer $token',
    };
  }
}
