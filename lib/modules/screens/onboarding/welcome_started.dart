import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
// ignore: unused_import
import "../auth/login_page.dart";

// الصفحة دي مسؤولة عن عرض صفحة البداية للتطبيق Welcome Screen
// استخدمنا StatelessWidget لأن محتويات الصفحة ثابتة ومش بتتغير أثناء الاستخدام
class WelcomeStarted extends StatelessWidget {
  const WelcomeStarted({super.key});

  @override
  // الدالة الأساسية اللي بنبني جواها شكل الصفحة
  Widget build(BuildContext context) {

    // بنجهز الهيكل الأساسي للصفحة
    return Scaffold(
      // تحديد لون خلفية الصفحة من AppColors
      backgroundColor: AppColors.background,

      // SafeArea بتحمي محتويات الصفحة من التداخل مع النوتش وشريط الحالة
      body: SafeArea(
        // بنضيف مسافات حوالين محتويات الصفحة
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24.0,
            vertical: 16.0,
          ),

          // بنرتب جميع عناصر الصفحة تحت بعض بشكل رأسي
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // الجزء العلوي اللي بيعرض لوجو المستشفى واسمها
              Row(
                children: [

                  // عرض لوجو المستشفى داخل شكل دائري
                  CircleAvatar(
                    radius: 24,
                    // بنجيب صورة اللوجو من ملفات الصور الموجودة في المشروع
                    backgroundImage: const AssetImage('images/logo.png'),
                    // لون الخلفية اللي بيظهر ورا الصورة
                    backgroundColor: AppColors.surface,
                  ),

                  // مسافة بين اللوجو واسم المستشفى
                  const SizedBox(width: 12),

                  // الجزء اللي بيعرض اسم المستشفى والجملة التعريفية
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // اسم المستشفى
                      Text(
                        context.tr('Grand Hospital'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),

                      // الجملة التعريفية بالمستشفى
                      Text(
                        context.tr('Care that puts you first'),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.greyText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // مسافة بين الجزء العلوي والصورة الرئيسية
              const SizedBox(height: 24),

              // الجزء ده بيعرض الصورة الرئيسية للدكتور والمريض
              // Expanded بتخلي الصورة تاخد المساحة المتاحة في الصفحة
              // ClipRRect بتخلي أطراف الصورة دائرية
              Expanded(
                child: ClipRRect(
                  // تحديد درجة استدارة أطراف الصورة
                  borderRadius: BorderRadius.circular(16.0),
                  // بنعرض الصورة من ملفات الصور الموجودة في المشروع
                  child: Image.asset(
                    'images/doctor_patient.png',
                    // الصورة بتاخد العرض المتاح بالكامل
                    width: double.infinity,
                    // بنخلي الصورة تغطي المساحة المحددة بالكامل
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // مسافة بين الصورة والعنوان الرئيسي
              const SizedBox(height: 24),

              // العنوان الرئيسي اللي بيرحب بالمستخدم
              Text(
                context.tr('Better care starts here.'),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),

              // مسافة بين العنوان والوصف
              const SizedBox(height: 12),

              // وصف مختصر بيوضح الخدمات اللي التطبيق بيقدمها للمستخدم
              Text(
                context.tr(
                  'Find trusted specialists, book your next visit and manage your care, all in one place.',
                ),
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.greyText,
                  height: 1.4,
                ),
              ),

              // مسافة بين الوصف ورسالة الأمان
              const SizedBox(height: 16),

              // الجزء ده بيعرض رسالة توضيحية عن أمان بيانات المستخدم
              Row(
                children: [

                  // أيقونة الأمان اللي بتظهر جنب الرسالة
                  Icon(
                    Icons.security_outlined,
                    size: 18,
                    color: AppColors.greyText,
                  ),

                  // مسافة بين أيقونة الأمان والنص
                  const SizedBox(width: 8),

                  // النص اللي بيوضح للمستخدم إن بياناته في أمان
                  Text(
                    context.tr('Secure, personal and always here for you.'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.greyText,
                    ),
                  ),
                ],
              ),

              // مسافة بين رسالة الأمان وزر البداية
              const SizedBox(height: 24),

              // الجزء ده مسؤول عن زر Get Started
              // الزر بيخلي المستخدم ينتقل لصفحة تسجيل الدخول
              SizedBox(
                // الزر بياخد عرض الصفحة بالكامل
                width: double.infinity,
                // تحديد ارتفاع الزر
                height: 50,

                child: ElevatedButton(

                  // الكود اللي بيتنفذ لما المستخدم يضغط على الزر
                  onPressed: () {
                    // بننقل المستخدم لصفحة تسجيل الدخول
                    // pushReplacement بتمسح صفحة البداية من سجل التنقل
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },

                  // التحكم في شكل الزر وألوانه
                  style: ElevatedButton.styleFrom(
                    // تحديد لون خلفية الزر
                    backgroundColor: AppColors.primary,
                    // تحديد شكل الزوايا بتاعة الزر
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  // النص اللي بيظهر جوه الزر
                  child: Text(
                    context.tr('Get Started'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // مسافة بين زر البداية والرسالة اللي بعده
              const SizedBox(height: 16),

              // الجزء ده بيعرض رسالة للمستخدم اللي عنده حساب بالفعل
              // RichText بيسمح لينا ننسق أجزاء مختلفة من النص
              Center(
                child: RichText(
                  text: TextSpan(

                    // النص الأول اللي بيسأل المستخدم إذا كان عنده حساب
                    text: context.tr('Already have an account? '),
                    style: TextStyle(
                      color: AppColors.greyText,
                      fontSize: 14,
                    ),

                    // الجزء التاني من النص اللي بيظهر بلون مختلف
                    children: [
                      TextSpan(
                        text: context.tr('Log In'),
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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