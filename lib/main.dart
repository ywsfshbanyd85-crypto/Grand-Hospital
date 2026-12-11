import "package:flutter/material.dart";
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:grand_hospital_app/modules/screens/splash_screen/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'modules/locale_notifier.dart';
import 'modules/notification_service.dart';
import 'modules/theme_notifier.dart';

// نقطة البداية للتطبيق، بتجهز الاتصال بـ Supabase وبتحمل الإعدادات قبل فتح الواجهة
Future<void> main() async {
  // لازم نضمن إن محرك فلاتر جاهز قبل ما ننفذ أي عمليات بتاخد وقت
  WidgetsFlutterBinding.ensureInitialized();

  // ربط التطبيق بمشروع Supabase باستخدام الرابط والمفتاح العام
  await Supabase.initialize(
    url: 'https://qowtbwyarrubujhivbnv.supabase.co',
    publishableKey: 'sb_publishable_CWHznAxdEE4XN4Xukx4t0A_qOrsfRnv',
  );

  // تحميل آخر إعدادات اختارها المستخدم (الثيم، اللغة، الإشعارات)
  await themeNotifier.load();
  await localeNotifier.load();
  await notificationService.load();

  // تشغيل الواجهة الرئيسية للتطبيق
  runApp(const MyApp());
}

// الكلاس ده هو الجذر بتاع التطبيق كله، وبيحدد الثيم واللغة وأول شاشة بتفتح
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // الدالة دي بتبني MaterialApp وبتتابع أي تغيير في الثيم أو اللغة لحظياً
  @override
  Widget build(BuildContext context) {
    // ListenableBuilder بيسمع للتغييرات في themeNotifier و localeNotifier ويعيد بناء الواجهة فوراً
    return ListenableBuilder(
      listenable: Listenable.merge([themeNotifier, localeNotifier]),
      builder: (context, _) {
        // MaterialApp هو الغلاف الأساسي للتطبيق وبيظبط اللغة والثيم والتنقل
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
          // تحديد وضع الألوان الحالي (فاتح ولا داكن) وتفاصيل كل ثيم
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
          // أول شاشة بتظهر أول ما التطبيق يشتغل
          home: const SplashScreen(),
        );
      },
    );
  }
}
