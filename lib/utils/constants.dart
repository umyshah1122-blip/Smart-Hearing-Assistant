import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF008577); // Deep Teal
  static const Color primaryLight = Color(0xFF339D91);
  static const Color primaryDark = Color(0xFF005D53);
  static const Color accent = Color(0xFFFF8C00); // Orange for 'Not Heard'
  static const Color success = Color(0xFF4CAF50); // Green for 'Heard'
  static const Color background = Color(0xFFF5F7FA); // Off-white/light grey
  static const Color cardBg = Colors.white;
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
}

class AppConstants {
  static const List<int> defaultFrequencies = [20000, 18000, 10000, 8000, 7000, 6000];
  static const String mlApiUrl = 'https://mock-ml-api.example.com/predict'; // Placeholder
}
