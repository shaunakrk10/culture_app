import 'package:flutter/material.dart';

class AppTheme {
  static const Color tealDark = Color(0xFF0D3D38);
  static const Color teal = Color(0xFF115E59);
  static const Color tealMid = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFF99F6E4);
  static const Color cream = Color(0xFFF0FDF9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color textDark = Color(0xFF134E4A);
  static const Color textMid = Color(0xFF6B7280);
  static const Color bgLight = Color(0xFFF8FAFC);

  static const LinearGradient headerGradient = LinearGradient(
    colors: [teal, tealMid],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration cardDecoration = BoxDecoration(
    color: white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(
        color: Color(0x0F0D3C38),
        blurRadius: 14,
        offset: Offset(0, 4),
      ),
    ],
  );
}