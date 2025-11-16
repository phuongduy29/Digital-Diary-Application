import 'package:memorygarden/models/diary_entry.dart'; 

class DiaryEntry {
  final String id;
  final String content;
  final String emotion;
  final DateTime createdAt;
  final String? imageUrl;
  final String? location;
  final String userId;
  final Map<String, dynamic>? metadata;

  DiaryEntry({
    required this.id,
    required this.content,
    required this.emotion,
    required this.createdAt,
    this.imageUrl,
    this.location,
    required this.userId,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'emotion': emotion,
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': imageUrl,
      'location': location,
      'userId': userId,
      'metadata': metadata ?? {},
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    final createdValue = map['createdAt'];
    DateTime parsedCreatedAt;
    if (createdValue is String) {
      parsedCreatedAt = DateTime.parse(createdValue);
    } else if (createdValue is int) {
      parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(createdValue);
    } else {
      parsedCreatedAt = DateTime.now();
    }
// 2. Lấy content từ 'noidung'
  final content = map['noidung']?.toString() ?? '';

  // 3. Lấy emotionId (int) rồi map sang key (giống AppConstants.emotions)
  final dynamic emotionIdDynamic = map['emotion_id'] ?? map['emotionId'];
  int emotionId;
  if (emotionIdDynamic is int) {
    emotionId = emotionIdDynamic;
  } else if (emotionIdDynamic is String) {
    emotionId = int.tryParse(emotionIdDynamic) ?? 0;
  } else {
    emotionId = 0;
  }
  const idToEmotionKey = {
    1: 'happy',
    2: 'sad',
    3: 'angry',
    4: 'excited',
    5: 'relaxed',
  };
  final emotionKey = idToEmotionKey[emotionId] ?? 'happy';

  /// Lấy chuỗi base64 (có thể null)
  final imageBase64 = map['image']?.toString() ?? '';

  // Chỉ gán imageUrl nếu imageBase64 khác null và không rỗng
  final imageUrl = (imageBase64 != null && imageBase64.isNotEmpty)
      ? imageBase64
      : null;
  
  // debug từng entry
  print('📝 [fromMap] id=${map['id']} '
        'content="$content" '
        'emotionKey=$emotionKey '
        'imageUrl=${imageUrl != null ? "[base64]" : "null"}');
        
  // 5. Lấy location và userId đúng key
  final location = map['location']?.toString();
  final userId = map['user_id']?.toString() ?? map['userId']?.toString() ?? '';

    return DiaryEntry(
    id: map['id']?.toString() ?? '',
    content: content,
    emotion: emotionKey,
    createdAt: parsedCreatedAt,
    imageUrl: imageUrl,
    location: location,
    userId: userId,
    metadata: map['metadata'] as Map<String, dynamic>?,
  );
}

  DiaryEntry copyWith({
    String? id,
    String? content,
    String? emotion,
    DateTime? createdAt,
    String? imageUrl,
    String? location,
    String? userId,
    Map<String, dynamic>? metadata,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      content: content ?? this.content,
      emotion: emotion ?? this.emotion,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      location: location ?? this.location,
      userId: userId ?? this.userId,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasLocation => location != null && location!.isNotEmpty;

  int get daysOld {
    final now = DateTime.now();
    return now.difference(createdAt).inDays;
  }

  int get wordCount {
    return content.split(' ').where((word) => word.isNotEmpty).length;
  }

  int get characterCount {
    return content.replaceAll(' ', '').length;
  }

  bool get isCreatedToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  bool get isCreatedThisWeek {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return createdAt.isAfter(weekAgo);
  }

  bool get isCreatedThisMonth {
    final now = DateTime.now();
    return createdAt.year == now.year && createdAt.month == now.month;
  }

  String get summary {
    if (content.length <= 100) return content;
    return '${content.substring(0, 97)}...';
  }

  String get timeOfDay {
    final hour = createdAt.hour;
    if (hour >= 5 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 17) return 'afternoon';
    if (hour >= 17 && hour < 21) return 'evening';
    return 'night';
  }

  String get season {
    final month = createdAt.month;
    if (month >= 3 && month <= 5) return 'spring';
    if (month >= 6 && month <= 8) return 'summer';
    if (month >= 9 && month <= 11) return 'autumn';
    return 'winter';
  }

  bool containsText(String searchText) {
    final lowerSearchText = searchText.toLowerCase();
    return content.toLowerCase().contains(lowerSearchText) ||
        emotion.toLowerCase().contains(lowerSearchText) ||
        (location?.toLowerCase().contains(lowerSearchText) ?? false);
  }

  T? getMetadata<T>(String key) {
    if (metadata == null) return null;
    final value = metadata![key];
    if (value is T) return value;
    return null;
  }

  Map<String, dynamic> setMetadata(String key, dynamic value) {
    final newMetadata = Map<String, dynamic>.from(metadata ?? {});
    newMetadata[key] = value;
    return newMetadata;
  }

  @override
  String toString() {
    return 'DiaryEntry(id: $id, content: $content, emotion: $emotion, createdAt: $createdAt, location: $location)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiaryEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
