import 'package:flutter/material.dart';

enum EmotionType {
  happy,
  sad,
  angry,
  neutral;

  String get plantType {
    switch (this) {
      case EmotionType.happy:
        return "🌸";
      case EmotionType.sad:
        return "🥀";
      case EmotionType.angry:
        return "🌵";
      case EmotionType.neutral:
      default:
        return "🌱";
    }
  }

  Color get color {
    switch (this) {
      case EmotionType.happy:
        return Colors.pink;
      case EmotionType.sad:
        return Colors.blueGrey;
      case EmotionType.angry:
        return Colors.red;
      case EmotionType.neutral:
      default:
        return Colors.green;
    }
  }
}
