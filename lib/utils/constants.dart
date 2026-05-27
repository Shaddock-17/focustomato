import 'package:flutter/material.dart';

class AppConstants {
  // Timer durations
  static const int focusSeconds = 25 * 60;
  static const int shortBreakSeconds = 5 * 60;
  static const int longBreakSeconds = 15 * 60;
  static const int sessionsBeforeLongBreak = 4;

  // Refined color palette
  static const Color focusColor = Color(0xFFFF6B6B);
  static const Color shortBreakColor = Color(0xFF4ECDC4);
  static const Color longBreakColor = Color(0xFF6C5CE7);

  static const Color bgColor = Color(0xFFF7F8FA);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFFA0A8B0);
  static const Color dividerColor = Color(0xFFEEF0F2);
  static const Color ringBgColor = Color(0xFFE8ECF0);

  static String formatSeconds(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
