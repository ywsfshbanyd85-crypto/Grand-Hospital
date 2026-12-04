import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'color.dart';

// الكلاس ده مسؤول عن إدارة الثيم (الوضع الفاتح أو الداكن) وحفظ اختيار المستخدم
class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  // بتقرا الاختيار المحفوظ لما التطبيق يفتح
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool('dark_mode') ?? false;
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    AppColors.isDark = dark;
    notifyListeners();
  }

  // بتغير الثيم وتحفظه
  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;
    AppColors.isDark = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }
}

// نسخة واحدة بنستخدمها في التطبيق كله
final themeNotifier = ThemeNotifier();