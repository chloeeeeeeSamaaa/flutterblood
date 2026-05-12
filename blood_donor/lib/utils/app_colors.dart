import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const primary = Color(0xFF7B1C1C);
  static const secondary = Color(0xFFB71C1C);
  static const accent = Color(0xFFC62828);
  static const light = Color(0xFFEF9A9A);

  // Background
  static const background = Color(0xFFF9F5F5);
  static const surface = Color(0xFFFFFFFF);
  static const cardBg = Color(0xFFFFF8F8);

  // Status
  static const available = Color(0xFF2E7D32);
  static const notAvailable = Color(0xFF757575);
  static const pending = Color(0xFFE65100);
  static const matched = Color(0xFF1565C0);
  static const fulfilled = Color(0xFF2E7D32);
  static const urgent = Color(0xFFB71C1C);
  static const cancelled = Color(0xFF757575);

  // Gradients
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF7B1C1C), Color(0xFFC62828)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientLight = LinearGradient(
    colors: [Color(0xFFFFF8F8), Color(0xFFFFEBEE)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}