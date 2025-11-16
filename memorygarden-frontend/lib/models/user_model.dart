// Đã loại bỏ import cloud_firestore
class UserModel {
  final String uid;
  final String email;        // Luôn sử dụng trường email nội bộ
  final String? displayName;
  final String? photoURL;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    required this.createdAt,
    required this.lastLoginAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': uid,                         // Đổi key gửi lên thành 'id' nếu backend yêu cầu
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    // Lấy uid từ 'id' hoặc fallback 'uid'
    final rawId = map['id']?.toString() ?? (map['uid'] as String?);
    if (rawId == null) {
      throw Exception('ID field is missing in user data');
    }

    // Lấy email từ 'email' hoặc fallback 'mail'
    final rawEmail = (map['email'] as String?) ?? (map['mail'] as String?);
    if (rawEmail == null) {
      throw Exception('Email/Mail field is missing in user data');
    }
// 3) Lấy displayName từ 'fullname'
    final rawDisplayName = map['fullname'] as String?;
  
  // 4) Lấy photoURL từ 'avatar'
    final rawPhotoURL = map['avatar'] as String?;
    // Parse createdAt
    final createdValue = map['createdAt'] ?? map['created_at'];
    DateTime parsedCreatedAt;
    if (createdValue is String) {
      parsedCreatedAt = DateTime.parse(createdValue);
    } else if (createdValue is int) {
      parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(createdValue);
    } else {
      parsedCreatedAt = DateTime.now(); // fallback
    }

    // Parse lastLoginAt
    final lastValue = (map['lastLoginAt'] ?? map['last_login_at'] ?? map['updated_at']);
    DateTime parsedLastLoginAt;
    if (lastValue is String) {
      parsedLastLoginAt = DateTime.parse(lastValue);
    } else if (lastValue is int) {
      parsedLastLoginAt = DateTime.fromMillisecondsSinceEpoch(lastValue);
    } else {
      parsedLastLoginAt = DateTime.now();
    }

    return UserModel(
      uid: rawId,
      email: rawEmail,
      displayName: rawDisplayName,
      photoURL: rawPhotoURL,
      createdAt: parsedCreatedAt,
      lastLoginAt: parsedLastLoginAt,
    );
  }

  UserModel copyWith({
    String? displayName,
    String? photoURL,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
