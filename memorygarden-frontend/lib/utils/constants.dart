import 'package:flutter/material.dart';

class AppConstants {
  // App Information
  static const String appName = 'Memory Garden';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Khu Vườn Ký Ức - Where memories bloom';

  // Firebase Collections
  static const String diaryCollection = 'diary_entries';
  static const String usersCollection = 'users';
  static const String storageImagesPath = 'diary_images';

  // Navigation Routes
  static const String homeRoute = '/';
  static const String diaryEntryRoute = '/diary-entry';
  static const String statisticsRoute = '/statistics';
  static const String settingsRoute = '/settings';

  // Animation Durations
  static const Duration quickAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration slowAnimation = Duration(milliseconds: 800);

  // Image Picker Configuration
  static const double maxImageWidth = 1200;
  static const double maxImageHeight = 1200;
  static const int imageQuality = 85;

  // Garden Layout
  static const double minPlantSize = 80.0;
  static const double maxPlantSize = 120.0;
  static const double plantSpacing = 16.0;
  static const int gridColumnCount = 3;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double defaultElevation = 2.0;

  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection';
  static const String generalErrorMessage = 'Something went wrong';
  static const String loadingMessage = 'Please wait...';
  static const String savingMessage = 'Planting your memory...';

  // Terms and Conditions
  static const String termsAndConditions = '''
1. Acceptance of Terms
By creating an account, you agree to be bound by these Terms and Conditions.

2. Privacy Policy
Your personal data will be handled in accordance with our Privacy Policy.

3. User Responsibilities
You are responsible for maintaining the confidentiality of your account.

4. Content Ownership
You retain ownership of all content you create in Memory Garden.

5. Termination
We reserve the right to terminate accounts that violate these terms.

6. Changes to Terms
We may modify these terms at any time, with notice to users.

7. Governing Law
These terms are governed by the laws of Vietnam.
''';

  // Garden Background Images
  static const List<String> gardenBackgrounds = [
    'https://images.pexels.com/photos/1408221/pexels-photo-1408221.jpeg',
    'https://images.pexels.com/photos/158028/bellingrath-gardens-alabama-landscape-scenic-158028.jpeg',
    'https://images.pexels.com/photos/1131407/pexels-photo-1131407.jpeg',
  ];

  // Emotion Data
  static const Map<String, EmotionData> emotions = {
    'happy': EmotionData(
      emoji: '😊',
      plant: '🌻',
      color: Colors.yellow,
      name: 'Happy',
      description: 'Joyful and content',
    ),
    'peaceful': EmotionData(
      emoji: '😌',
      plant: '🍀',
      color: Colors.green,
      name: 'Peaceful',
      description: 'Calm and serene',
    ),
    'excited': EmotionData(
      emoji: '🤗',
      plant: '🌸',
      color: Colors.pink,
      name: 'Excited',
      description: 'Enthusiastic and energetic',
    ),
    'loved': EmotionData(
      emoji: '🥰',
      plant: '🌹',
      color: Colors.red,
      name: 'Loved',
      description: 'Feeling loved and appreciated',
    ),
    'neutral': EmotionData(
      emoji: '😐',
      plant: '🌱',
      color: Colors.grey,
      name: 'Neutral',
      description: 'Neither positive nor negative',
    ),
    'sad': EmotionData(
      emoji: '😢',
      plant: '🌿',
      color: Colors.blue,
      name: 'Sad',
      description: 'Feeling down or blue',
    ),
    'angry': EmotionData(
      emoji: '😠',
      plant: '🌵',
      color: Colors.deepOrange,
      name: 'Angry',
      description: 'Frustrated or annoyed',
    ),
    'anxious': EmotionData(
      emoji: '😰',
      plant: '🌾',
      color: Colors.purple,
      name: 'Anxious',
      description: 'Worried or nervous',
    ),
  };

  // Plant Growth Stages
  static const List<PlantStage> plantStages = [
    PlantStage(
      emoji: '🌱',
      name: 'Seedling',
      daysRequired: 0,
    ),
    PlantStage(
      emoji: '🌿',
      name: 'Sprout',
      daysRequired: 3,
    ),
    PlantStage(
      emoji: '🌺',
      name: 'Budding',
      daysRequired: 7,
    ),
    PlantStage(
      emoji: '🌸',
      name: 'Blooming',
      daysRequired: 14,
    ),
  ];

  // Statistics Chart Colors
  static const List<Color> chartColors = [
    Colors.green,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
  ];
}

class EmotionData {
  final String emoji;
  final String plant;
  final Color color;
  final String name;
  final String description;

  const EmotionData({
    required this.emoji,
    required this.plant,
    required this.color,
    required this.name,
    required this.description,
  });
}

class PlantStage {
  final String emoji;
  final String name;
  final int daysRequired;

  const PlantStage({
    required this.emoji,
    required this.name,
    required this.daysRequired,
  });
}

// Validation Constants
class ValidationConstants {
  static const int minDiaryLength = 3;
  static const int maxDiaryLength = 1000;
  static const int maxTitleLength = 100;
  static const int maxLocationLength = 100;
}

// API Response Messages
class ApiMessages {
  static const String success = 'Success';
  static const String error = 'Error';
  static const String notFound = 'Not Found';
  static const String serverError = 'Server Error';
  static const String networkError = 'Network Error';
  static const String invalidInput = 'Invalid Input';
  static const String unauthorized = 'Unauthorized';
}

// Shared Preferences Keys
class PrefsKeys {
  static const String themeMode = 'theme_mode';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
  static const String isFirstTime = 'is_first_time';
  static const String lastSyncTime = 'last_sync_time';
}

// Analytics Events
class AnalyticsEvents {
  static const String diaryCreated = 'diary_created';
  static const String diaryUpdated = 'diary_updated';
  static const String diaryDeleted = 'diary_deleted';
  static const String imageUploaded = 'image_uploaded';
  static const String statisticsViewed = 'statistics_viewed';
  static const String errorOccurred = 'error_occurred';
}

// Feature Flags
class FeatureFlags {
  static const bool enableLocationTracking = true;
  static const bool enableImageUpload = true;
  static const bool enableStatistics = true;
  static const bool enableSharing = false;
  static const bool enableBackup = false;
  static const bool enableDarkMode = true;
}
