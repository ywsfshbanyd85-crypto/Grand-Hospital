import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// الكلاس ده مسؤول عن إدارة لغة التطبيق (عربي أو إنجليزي) وحفظ اختيار المستخدم
class LocaleNotifier extends ChangeNotifier {
  static const String _prefKey = 'arabic_language';

  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  // قراءة اللغة المحفوظة عند تشغيل التطبيق
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final arabic = prefs.getBool(_prefKey) ?? false;
    _locale = arabic ? const Locale('ar') : const Locale('en');
    notifyListeners();
  }

  // تغيير اللغة وحفظها
  Future<void> setArabic(bool value) async {
    _locale = value ? const Locale('ar') : const Locale('en');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, value);
  }
}

// نسخة واحدة بنستخدمها في التطبيق كله
final localeNotifier = LocaleNotifier();
