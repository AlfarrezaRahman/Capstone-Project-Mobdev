import 'package:flutter/material.dart';
import '../models/mood_entry.dart';

class MoodStyle {
  static Color colorFor(MoodType mood) {
    switch (mood) {
      case MoodType.senang:
        return const Color(0xFFFFCA28);
      case MoodType.sedih:
        return const Color(0xFF42A5F5);
      case MoodType.marah:
        return const Color(0xFFEF5350);
      case MoodType.tenang:
        return const Color(0xFF26C6DA);
      case MoodType.cemas:
        return const Color(0xFF9575CD);
      case MoodType.bersemangat:
        return const Color(0xFFF06292);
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
        return Icons.sentiment_satisfied_alt;
      case MoodType.cemas:
        return Icons.sentiment_neutral;
      case MoodType.bersemangat:
        return Icons.mood;
    }
  }
}