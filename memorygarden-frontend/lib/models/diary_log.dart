// lib/models/diary_log.dart
class DiaryLog {
  final String id;
  final String diaryId;
  final DateTime dateCreate;
  final DateTime dateUpdate;
  final String valueDiary;

  DiaryLog({
    required this.id,
    required this.diaryId,
    required this.dateCreate,
    required this.dateUpdate,
    required this.valueDiary,
  });

  factory DiaryLog.fromMap(Map<String, dynamic> map) {
    return DiaryLog(
      id: map['id']?.toString() ?? '',
      diaryId: map['id_diary']?.toString() ?? '',
      dateCreate: DateTime.parse(map['date_create'] as String),
      dateUpdate: DateTime.parse(map['date_update'] as String),
      valueDiary: map['value_diary']?.toString() ?? '',
    );
  }
}
