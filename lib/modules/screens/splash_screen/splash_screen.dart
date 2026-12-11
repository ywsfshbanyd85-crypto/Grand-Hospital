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
    // هنا بنجهز شاشة البداية وبنحدد الصفحة اللي هتفتح بعدها
    return AnimatedSplashScreen(
      duration: 2000,
      nextScreen: const WelcomeStarted(),
      splashIconSize: double.infinity,
      backgroundColor: AppColors.background,
      splashTransition: SplashTransition.fadeTransition,

      // هنا بنصمم محتويات شاشة السبلاش
      splash: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.background,

        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24.0,
          ),

          // هنا بنرتب العناصر ونوزعها جوه الشاشة
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // هنا بنعرض لوجو المستشفى
              Image.asset(
                'images/logo.png',
                width: 180,
              ),

              const SizedBox(height: 24),

              // هنا بنعرض اسم المستشفى
              Text(
                context.tr('Grand Hospital'),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),

              const SizedBox(height: 8),

              // هنا بنعرض الجملة التعريفية بالمستشفى
              Text(
                context.tr('Expert care. A healthier tomorrow.'),
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyText,
                ),
              ),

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