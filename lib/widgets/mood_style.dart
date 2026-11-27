import 'package:flutter/material.dart';
import '../models/mood_entry.dart';

class MoodStyle {
  static Color colorFor(MoodType mood) {
    switch (mood) {
      case MoodType.senang:
        return const Color(0xFFFFB300);
      case MoodType.sedih:
        return const Color(0xFF42A5F5);
      case MoodType.marah:
        return const Color(0xFFEF5350);
      case MoodType.tenang:
        return const Color(0xFF26A69A);
      case MoodType.cemas:
        return const Color(0xFFAB47BC);
      case MoodType.bersemangat:
        return const Color(0xFFFF7043);
    }
  }

  static IconData iconFor(MoodType mood) {
    switch (mood) {
      case MoodType.senang:
        return Icons.sentiment_very_satisfied;
      case MoodType.sedih:
        return Icons.sentiment_dissatisfied;
      case MoodType.marah:
        return Icons.sentiment_very_dissatisfied;
      case MoodType.tenang:
        return Icons.self_improvement;
      case MoodType.cemas:
        return Icons.psychology_alt;
      case MoodType.bersemangat:
        return Icons.bolt;
    }
  }
}