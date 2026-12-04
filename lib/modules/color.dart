import 'package:flutter/material.dart';

// الكلاس ده بيجمع كل ألوان التطبيق في مكان واحد وبيغيرها حسب الوضع الفاتح أو الداكن
class AppColors {
  static bool isDark = false;

  // اللون الأساسي للتطبيق
  static Color get primary => const Color(0xFF1A73E8);
  static Color get darkText =>
      isDark ? const Color(0xFFE8EAED) : const Color(0xFF1F2D3D);
  static Color get greyText =>
      isDark ? const Color(0xFF9AA4B2) : const Color(0xFF6B7785);
  static Color get cardBackground =>
      isDark ? const Color(0xFF1E2A3A) : const Color(0xFFE8F0FB);
  static Color get searchBackground =>
      isDark ? const Color(0xFF1B232E) : const Color(0xFFF1F5FA);
  static Color get greenText =>
      isDark ? const Color(0xFF5FD18A) : const Color(0xFF2E9E5B);
  static Color get greenBackground =>
      isDark ? const Color(0xFF1B3A2A) : const Color(0xFFDDF3E6);
  static Color get border =>
      isDark ? const Color(0xFF2B3544) : const Color(0xFFE3E8F0);

  // ألوان الخلفيات والأسطح الرئيسية
  static Color get background =>
      isDark ? const Color(0xFF0F141B) : Colors.white;
  static Color get surface =>
      isDark ? const Color(0xFF161D27) : Colors.white;
}