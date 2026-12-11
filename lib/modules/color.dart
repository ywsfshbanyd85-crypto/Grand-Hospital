import 'package:flutter/material.dart';

// الكلاس ده بيجمع كل ألوان التطبيق في مكان واحد وبيبدلها حسب الوضع الفاتح أو الداكن
class AppColors {
  // المتغير ده بيحدد إحنا في الوضع الداكن ولا الفاتح
  static bool isDark = false;

  // اللون الأساسي للتطبيق (الأزرق)
  static Color get primary => const Color(0xFF1A73E8);

  // لون النصوص الرئيسية
  static Color get darkText =>
      isDark ? const Color(0xFFE8EAED) : const Color(0xFF1F2D3D);

  // لون النصوص الفرعية والوصف
  static Color get greyText =>
      isDark ? const Color(0xFF9AA4B2) : const Color(0xFF6B7785);

  // لون خلفية الكروت المميزة
  static Color get cardBackground =>
      isDark ? const Color(0xFF1E2A3A) : const Color(0xFFE8F0FB);

  // لون خلفية مربعات البحث والحقول
  static Color get searchBackground =>
      isDark ? const Color(0xFF1B232E) : const Color(0xFFF1F5FA);

  // لون النصوص الخضراء في رسائل التأكيد والحالة
  static Color get greenText =>
      isDark ? const Color(0xFF5FD18A) : const Color(0xFF2E9E5B);

  // لون الخلفية الخضراء الخفيفة للشارات
  static Color get greenBackground =>
      isDark ? const Color(0xFF1B3A2A) : const Color(0xFFDDF3E6);

  // لون الإطارات والخطوط الفاصلة
  static Color get border =>
      isDark ? const Color(0xFF2B3544) : const Color(0xFFE3E8F0);

  // لون خلفية الصفحات الرئيسية
  static Color get background =>
      isDark ? const Color(0xFF0F141B) : Colors.white;

  // لون خلفية الكروت والأشرطة
  static Color get surface =>
      isDark ? const Color(0xFF161D27) : Colors.white;
}
