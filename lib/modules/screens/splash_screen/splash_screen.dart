import 'package:flutter/material.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/onboarding/welcome_started.dart';

// الكلاس ده مسؤول عن شاشة البداية (Splash Screen) اللي بتظهر أول ما التطبيق يفتح
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  // هنا بنبني شكل شاشة البداية
  @override
  Widget build(BuildContext context) {
    // AnimatedSplashScreen بتعرض شاشة البداية لمدة ثانيتين (2000 مللي ثانية) وبعدها تنقلنا تلقائياً لشاشة الترحيب
    return AnimatedSplashScreen(
      duration: 2000,
      nextScreen: const WelcomeStarted(),
      splashIconSize: double.infinity,
      backgroundColor: AppColors.background,
      // splashTransition بتحدد حركة الاختفاء التدريجي (Fade) عند الانتقال للشاشة اللي بعدها
      splashTransition: SplashTransition.fadeTransition,

      // تصميم محتوى شاشة البداية جوه Container بياخد عرض وطول الشاشة بالكامل
      splash: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.background,

        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24.0,
          ),

          // Column بترتب اللوجو واسم المستشفى والجملة الترحيبية تحت بعض في نص الشاشة
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Spacer بياخد مسافة مرنة فوق اللوجو علشان يزق المحتوى للنص
              const Spacer(),

              // عرض صورة لوجو المستشفى من مجلد الصور بعرض 180
              Image.asset(
                'images/logo.png',
                width: 180,
              ),

              const SizedBox(height: 24),

              // عرض اسم المستشفى مترجم حسب اللغة الحالية للتطبيق
              Text(
                context.tr('Grand Hospital'),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),

              const SizedBox(height: 8),

              // عرض الجملة التعريفية بالمستشفى تحت الاسم
              Text(
                context.tr('Expert care. A healthier tomorrow.'),
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyText,
                ),
              ),

              // Spacer تاني تحت علشان يوازن المسافات ويخلي الجملة الأخيرة في أسفل الشاشة
              const Spacer(),

              // هنا بنعرض الجملة اللي في آخر الشاشة
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 30.0,
                ),
                child: Text(
                  context.tr('Your health, in trusted hands'),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.greyText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}