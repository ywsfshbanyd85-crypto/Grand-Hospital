import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/book a service/radiology & imaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// الشاشة دي بتعرض تفاصيل خدمة الأشعة والتصوير الطبي وطريقة التحضير ليها
class RadiologyImagingDetailsScreen extends StatelessWidget {
  const RadiologyImagingDetailsScreen({super.key});

  // --- دالة الاتصال بـ Supabase وحفظ بيانات الخدمة ---
  Future<void> _saveServiceToSupabase() async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('services').upsert({
        'service_id': 4, // معرف الخدمة (Radiology & Imaging)
        'service_name': 'Radiology & Imaging',
        'description':
            'X-ray, ultrasound, CT & MRI scans to support accurate diagnosis and treatment planning.',
        'price': 400.00,
        'duration': 40,
      });
    } catch (e) {
      // التعامل مع أي خطأ بسلاسة في الخلفية دون تعطيل انتقال المستخدم
    }
  }

  // --- بناء الواجهة ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // --- شريط العنوان ---
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            context.backArrowIcon,
            color: AppColors.darkText,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr('Service Details'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // --- المحتوى القابل للتمرير ---
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- صورة الخدمة ---
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        height: 185,
                        color: AppColors.cardBackground,
                        child: Image.asset(
                          'images/radiology & rmaging.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              Icons.center_focus_weak,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // --- تصنيف الخدمة ---
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        context.tr('Healthcare Services'),
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // --- عنوان الخدمة والوصف ---
                    Text(
                      context.tr('Radiology & Imaging'),
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'X-ray, ultrasound, CT & MRI scans to support accurate diagnosis and treatment planning.',
                      ),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // --- بطاقتا المدة المتوقعة والسعر ---
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Estimated duration'),
                                  style: TextStyle(
                                    color: AppColors.greyText,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.tr('15–40 min'),
                                  style: TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Service price'),
                                  style: TextStyle(
                                    color: AppColors.greyText,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.tr('from 400 EGP'),
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    // --- تعليمات التحضير ---
                    Text(
                      context.tr('How to prepare'),
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr(
                        '• Wear comfortable clothing and remove metal accessories.\n'
                        '• Follow fasting instructions if required for your scan.\n'
                        '• Tell the team if you may be pregnant or have implants.\n'
                        '• Bring previous imaging reports and doctor referral.',
                      ),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // --- موقع الخدمة ---
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Service location'),
                                style: TextStyle(
                                  color: AppColors.greyText,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr(
                                  'Grand Hospital · Radiology, Ground Floor',
                                ),
                                style: TextStyle(
                                  color: AppColors.darkText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // --- ملاحظة التقرير ---
                    Text(
                      context.tr(
                        'Your report is usually ready within 24 hours.',
                      ),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // --- زر حجز الخدمة السفلي ---
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    // إرسال وحفظ بيانات الخدمة في Supabase في جدول services
                    await _saveServiceToSupabase();

                    if (!context.mounted) return;
                    // الجزء ده مسؤول عن الانتقال لصفحة اختيار الميعاد
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const BookRadiologyImagingScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    context.tr('Book This Service'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
