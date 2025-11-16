import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:memorygarden/models/diary_entry.dart';
import 'package:memorygarden/services/api_service.dart';
import 'package:memorygarden/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:memorygarden/utils/constants.dart';
import 'package:memorygarden/models/diary_log.dart';

class DiaryProvider extends ChangeNotifier {
  final ApiService _apiService;
  final AuthService _authService;

  String? _authToken;

  List<DiaryEntry> _entries = [];
  bool _isLoading = false;
  String? _error;
  Map<String, int> _emotionStats = {};

  DiaryProvider()
      : _apiService = ApiService(client: http.Client()),
        _authService = AuthService(apiService: ApiService(client: http.Client()));

  void setAuthToken(String? token) {
    _authToken = token;
  }

  List<DiaryEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, int> get emotionStats => _emotionStats;

  List<DiaryEntry> get sortedEntries {
    final sorted = List<DiaryEntry>.from(_entries);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  Map<String, List<DiaryEntry>> get entriesByEmotion {
    final Map<String, List<DiaryEntry>> grouped = {};
    for (var entry in _entries) {
      if (!grouped.containsKey(entry.emotion)) {
        grouped[entry.emotion] = [];
      }
      grouped[entry.emotion]!.add(entry);
    }
    return grouped;
  }

  List<DiaryEntry> getEntriesByDateRange(DateTime start, DateTime end) {
    return _entries.where((entry) {
      return entry.createdAt.isAfter(start) &&
             entry.createdAt.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Future<void> loadEntries() async {
    _setLoading(true);
    try {
      final token = _authToken;
      if (token == null) throw Exception('Not authenticated');
      final data = await _apiService.getDiaries(token);
      _entries = data.map<DiaryEntry>((e) => DiaryEntry.fromMap(e)).toList();
      await _updateEmotionStats();
      _setError(null);
    } catch (e) {
      _setError('Failed to load entries: $e');
    } finally {
      _setLoading(false);
    }
  }

  // CHỈ SỬA PHẦN NÀY: gửi đúng 'noidung' và 'emotion_id' dạng số
  Future<void> addEntry({
    required String userId,
    required String content,
    required String emotionId,
    File? imageFile,
    String? location,
  }) async {
    _setLoading(true);
    try {
      final token = _authToken;
      if (token == null) throw Exception('Not authenticated');

      final Map<String, dynamic> data = {
        'noidung': content,
        'emotion_id': int.parse(emotionId),
        if (location != null) 'location': location,
      };

      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        final base64Image = base64Encode(bytes);
        data['image'] = base64Image;
      }

      await _apiService.createDiary(data, token);
      await loadEntries();
      _setError(null);
    } catch (e) {
      _setError('Failed to add entry: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateEntry(DiaryEntry entry, {File? newImageFile}) async {
  _setLoading(true);
  try {
    final token = _authToken;
    if (token == null) throw Exception('Not authenticated');

    // 1) Map lại emotion string → emotion_id (int)
    const emotionMap = {
      'happy': 1,
      'sad': 2,
      'angry': 3,
      'excited': 4,
      'relaxed': 5,
    };
    final eid = emotionMap[entry.emotion.toLowerCase()] ?? 1;

    // 2) Chuẩn bị payload theo API Laravel
    final Map<String, dynamic> data = {
      'emotion_id': eid,
      'noidung': entry.content,  // API mong muốn key 'noidung'
      if (entry.location != null) 'location': entry.location,
    };

    // 3) Nếu có ảnh mới, encode base64 và thêm vào
    if (newImageFile != null) {
      final bytes = await newImageFile.readAsBytes();
      final String encodedImage = base64Encode(bytes);
      data['image'] = encodedImage;
    } else if (entry.imageUrl != null) {
      // Hoặc nếu bạn muốn giữ lại ảnh cũ đã load,
      // bạn có thể gửi lại trường 'image' với base64 cũ
      data['image'] = entry.imageUrl;
    }

    // 4) Gọi API
    await _apiService.updateDiary(entry.id, data, token);

    // 5) Reload lại danh sách
    await loadEntries();
    _setError(null);
  } catch (e) {
    _setError('Failed to update entry: $e');
    rethrow;
  } finally {
    _setLoading(false);
  }
}

  Future<void> deleteEntry(DiaryEntry entry) async {
    _setLoading(true);
    try {
      final token = _authToken;
      if (token == null) throw Exception('Not authenticated');
      await _apiService.deleteDiary(entry.id, token);
      _entries.removeWhere((e) => e.id == entry.id);
      await _updateEmotionStats();
      _setError(null);
    } catch (e) {
      _setError('Failed to delete entry: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _updateEmotionStats() async {
    try {
      final stats = <String, int>{};
      for (var entry in _entries) {
        stats[entry.emotion] = (stats[entry.emotion] ?? 0) + 1;
      }
      _emotionStats = stats;
      notifyListeners();
    } catch (e) {
      print('Failed to update emotion stats: $e');
    }
  }

  Map<String, int> getEmotionStatsByDateRange(DateTime start, DateTime end) {
    final entriesInRange = getEntriesByDateRange(start, end);
    final Map<String, int> stats = {};
    for (var entry in entriesInRange) {
      stats[entry.emotion] = (stats[entry.emotion] ?? 0) + 1;
    }
    return stats;
  }

  List<MapEntry<String, int>> getTopEmotions([int limit = 5]) {
    final sortedStats = _emotionStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedStats.take(limit).toList();
  }

  List<DiaryEntry> searchEntries(String query) {
    if (query.isEmpty) return _entries;
    final lowercaseQuery = query.toLowerCase();
    return _entries.where((entry) {
      return entry.content.toLowerCase().contains(lowercaseQuery) ||
             entry.emotion.toLowerCase().contains(lowercaseQuery) ||
             (entry.location?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  List<DiaryEntry> filterByEmotion(String emotion) {
    return _entries.where((entry) => entry.emotion == emotion).toList();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  PlantStage getPlantStage(DiaryEntry entry) {
    final daysSinceCreation = DateTime.now().difference(entry.createdAt).inDays;
    for (var i = AppConstants.plantStages.length - 1; i >= 0; i--) {
      if (daysSinceCreation >= AppConstants.plantStages[i].daysRequired) {
        return AppConstants.plantStages[i];
      }
    }
    return AppConstants.plantStages.first;
  }

  List<ChartData> getWeeklyEmotionData() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final List<ChartData> data = [];
    for (var i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final entriesForDay = _entries.where((entry) {
        return entry.createdAt.year == day.year &&
               entry.createdAt.month == day.month &&
               entry.createdAt.day == day.day;
      }).length;
      data.add(ChartData(date: day, count: entriesForDay));
    }
    return data;
  }
  Future<List<DiaryLog>> getDiaryLogs(String diaryId) async {
    final token = _authToken;
    if (token == null) throw Exception('Not authenticated');
    final data = await _apiService.getDiaryLogs(diaryId, token);
    return data
        .map<DiaryLog>((e) => DiaryLog.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}

class ChartData {
  final DateTime date;
  final int count;

  ChartData({
    required this.date,
    required this.count,
  });
    // Lấy lịch sử chỉnh sửa nhật ký
  
}
