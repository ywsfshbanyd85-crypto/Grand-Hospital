import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/Select%20Appointment/select_appointment_screen.dart';

// الكلاس ده مسؤول عن عرض صفحة تفاصيل أي خدمة طبية جاية من Supabase
class ServiceDetailsScreen extends StatelessWidget {
  // بيانات الخدمة الطبية المختارة من جدول services
  final ServiceModel service;

  const ServiceDetailsScreen({super.key, required this.service});

  // الدالة دي بتبني شكل صفحة تفاصيل الخدمة بالكامل
  @override
  Widget build(BuildContext context) {
    // Scaffold هو الهيكل الأساسي للشاشة
    return Scaffold(
      backgroundColor: AppColors.background,
      // AppBar ده الشريط العلوي اللي فيه زرار الرجوع وعنوان الصفحة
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
      // SafeArea بتحافظ على المحتوى بعيد عن حواف الشاشة وشريط الحالة
      body: SafeArea(
        // Column بترتب محتوى الصفحة فوق وزرار الحجز ثابت تحت
        child: Column(
          children: [
            // Expanded بتخلي جزء التفاصيل ياخد كل المساحة المتاحة ويسكرول لو طويل
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // هنا بنعرض صورة الخدمة جوه إطار بحواف دائرية، ولو الصورة مش موجودة بنعرض أيقونة بديلة
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        height: 185,
                        color: AppColors.cardBackground,
                        child: Image.asset(
                          service.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Icon(
                              service.icon,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // شارة صغيرة بتوضح إن الصفحة دي تبع قسم الخدمات الصحية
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

                    // اسم الخدمة الكبير وتحته وصف مختصر بيشرح الخدمة بتتعمل ليه
                    Text(
                      context.tr(service.serviceName),
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(service.description),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // صف فيه كارتين جنب بعض: واحد بيعرض المدة المتوقعة والتاني بيعرض السعر المبدئي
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
                                  context.tr(service.durationLabel),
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
                                  context.tr(service.priceLabel),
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

                    // القسم ده بيشرح للمريض التعليمات اللي لازم يعملها قبل ما ييجي للخدمة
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
                      context.tr(service.preparation),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // هنا بنعرض مكان تنفيذ الخدمة جوه المستشفى (الدور والقسم)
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
                                context.tr(service.location),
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

                    // ملاحظة التقرير
                    Text(
                      context.tr(service.reportNote),
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // الشريط السفلي الثابت اللي فيه زرار الحجز؛ لما يتضغط عليه بنفتح صفحة المواعيد الموحدة ونبعتلها الخدمة
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  // لما المستخدم يضغط على الزرار بننقله لصفحة اختيار الموعد الموحدة ونبعت معاه الخدمة
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SelectAppointmentScreen(service: service),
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
                    style: const TextStyle(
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
