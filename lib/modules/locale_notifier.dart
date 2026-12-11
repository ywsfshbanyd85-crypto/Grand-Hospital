import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// الكلاس ده مسؤول عن تغيير لغة التطبيق (عربي أو إنجليزي) وحفظ اختيار المستخدم على الجهاز
class LocaleNotifier extends ChangeNotifier {
  // اسم المفتاح اللي بنخزن تحته اللغة في ذاكرة الموبايل
  static const String _prefKey = 'arabic_language';

  // اللغة الحالية للتطبيق (الافتراضي إنجليزي)
  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  // الدالة دي بتقرأ اللغة المحفوظة من SharedPreferences أول ما التطبيق يفتح
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final arabic = prefs.getBool(_prefKey) ?? false;
    _locale = arabic ? const Locale('ar') : const Locale('en');
    notifyListeners();
  }

  // الدالة دي بتغير اللغة فوراً وتبلغ الواجهة تعيد البناء وتحفظ الاختيار الجديد
  Future<void> setArabic(bool value) async {
    _locale = value ? const Locale('ar') : const Locale('en');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, value);
  }
}

// نسخة واحدة بنستخدمها في التطبيق كله للتحكم في اللغة
final localeNotifier = LocaleNotifier();
