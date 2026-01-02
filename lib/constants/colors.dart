// ==========================================
// FILE: lib/constants/colors.dart
// ==========================================
import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF05070A);
  static const Color backgroundSecondary = Color(0xFF0A0C10);
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color accentPurple = Color(0xFF818CF8);
  static const Color accentGreen = Color(0xFF4ADE80);
  static const Color accentRed = Color(0xFFF87171);
  static const Color accentYellow = Color(0xFFFBBF24);
  static const Color accentOrange = Color(0xFFFB923C);
  
  static Color glass({double opacity = 0.05}) => 
    Colors.white.withOpacity(opacity);
  
  static Color border({double opacity = 0.1}) => 
    Colors.white.withOpacity(opacity);
}

