// ==========================================
// FILE: lib/constants/text_styles.dart
// ==========================================
import 'package:flutter/material.dart';
// import 'colors.dart';

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    color: Colors.white,
    fontSize: 48,
    fontWeight: FontWeight.w900,
    height: 1.2,
  );

  static const TextStyle heading2 = TextStyle(
    color: Colors.white,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heading3 = TextStyle(
    color: Colors.white,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    color: Colors.white,
    fontSize: 14,
  );

  static TextStyle subtitle = TextStyle(
    color: Colors.grey[600],
    fontSize: 12,
  );

  static TextStyle caption = TextStyle(
    color: Colors.grey[600],
    fontSize: 10,
  );

  static TextStyle captionBold = TextStyle(
    color: Colors.grey[600],
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );
}
