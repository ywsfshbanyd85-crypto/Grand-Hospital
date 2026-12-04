import "package:flutter/material.dart";
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:grand_hospital_app/modules/screens/onboarding/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'modules/locale_notifier.dart';
import 'modules/notification_service.dart';
import 'modules/theme_notifier.dart';

// نقطة البداية لتشغيل التطبيق وتجهيز الإعدادات الأساسية قبل فتح الشاشة
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // هنا بنربط التطبيق بـ Supabase بالـ URL والمفتاح بتوع المشروع
  await Supabase.initialize(
    url: 'https://qowtbwyarrubujhivbnv.supabase.co',
    publishableKey: 'sb_publishable_CWHznAxdEE4XN4Xukx4t0A_qOrsfRnv',
  );

  // بنحمل إعدادات الثيم واللغة والإشعارات المحفوظة قبل ما نفتح التطبيق
  await themeNotifier.load();
  await localeNotifier.load();
  await notificationService.load();

  runApp(const MyApp());
}

// الكلاس ده هو الجذر الرئيسي للتطبيق، وبيحدد الثيم واللغة وأول شاشة بتفتح
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // الفنكشن دي بتبني واجهة التطبيق وبتتابع تغييرات الثيم واللغة أول بأول
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeNotifier, localeNotifier]),
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          debugShowCheckedModeBanner: false,
          locale: localeNotifier.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // هنا بنحدد شكل الصفحة والألوان في الوضع الفاتح والوضع الداكن
          themeMode: themeNotifier.mode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A73E8)),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F141B),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1A73E8),
              brightness: Brightness.dark,
            ),
          ),
          // أول شاشة بتظهر للمستخدم هي شاشة البداية (SplashScreen)
          home: const SplashScreen(),
        );
      },
    );
  }
}