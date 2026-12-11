import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/appointments_data.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';

// الصفحة دي بتعرض المواعيد اللي المريض حجزها وتخليه يقدر يلغيها
class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة مواعيدي
class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  // رقم التاب الحالي في شريط التنقل السفلي
  int _currentIndex = 1;

  // الدالة دي بتبني واجهة صفحة مواعيدي وبتعرض المواعيد المحجوزة أو رسالة إن مفيش حجوزات
  @override
  Widget build(BuildContext context) {
    // بنجيب قائمة المواعيد المحجوزة حالياً من AppointmentsManager
    final allAppointments = AppointmentsManager.appointments;

    // PopScope بتمنع الرجوع بزر الموبايل لأن التنقل في الشاشات الرئيسية بيتم من الشريط السفلي
    return PopScope(
      canPop: false,
      // Scaffold هو الهيكل الأساسي للشاشة (الشريط العلوي والمحتوى والشريط السفلي)
      child: Scaffold(
        backgroundColor: AppColors.background,

        // الشريط العلوي اللي بيعرض عنوان الصفحة من غير زرار رجوع
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            context.tr('My Appointments'),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ),

        // --- محتوى الصفحة ---
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // --- عداد المواعيد ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                context.trBookedCount(allAppointments.length),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
              ),
            ),
            const SizedBox(height: 16),

            // Expanded بتخلي منطقة عرض المواعيد تاخد باقي المساحة الفاضية في الشاشة
            Expanded(
              // لو قائمة المواعيد فاضية بنعرض أيقونة ورسالة، ولو فيها مواعيد بنعرضها في ListView
              child: allAppointments.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 48,
                            color: AppColors.greyText.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.tr('No appointments booked yet'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.greyText,
                            ),
                          ),
                        ],
                      ),
                    )
                  // ListView.builder بتبني كروت المواعيد واحد واحد، وزودنا 1 في العدد علشان سطر المساعدة في الآخر
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: allAppointments.length + 1,
                      itemBuilder: (context, index) {
                        // لو وصلنا لآخر عنصر بعد المواعيد بنعرض سطر المساعدة، غير كده بنعرض كارت الموعد
                        if (index == allAppointments.length) {
                          return _buildHelpFooter();
                        }
                        return _buildAppointmentCard(allAppointments[index]);
                      },
                    ),
            ),
          ],
        ),

        // شريط التنقل السفلي، ولما المستخدم يضغط على تاب بننقله للشاشة المناسبة ونمسح اللي قبلها
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.greyText,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });

            // الجزء ده مسؤول عن التنقل بين صفحات الناف بار السفلي
            switch (index) {
              case 0:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
                break;
              case 1:
                break;
              case 2:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HealthcareServicesScreen(),
                  ),
                  (route) => false,
                );
                break;
              case 3:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                  (route) => false,
                );
                break;
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.home),
              ),
              label: context.tr('Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month),
              ),
              label: context.tr('Appointments'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.grid_view),
              ),
              label: context.tr('Services'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person),
              ),
              label: context.tr('Profile'),
            ),
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني كارت الموعد المحجوز (الحالة، رقم الحجز، الصورة والاسم، الميعاد، وزرار الإلغاء)
  Widget _buildAppointmentCard(AppointmentModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الصف الأول: شارة "مؤكد" على الشمال ورقم الحجز المرجعي على اليمين
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.tr('Confirmed'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.greenText,
                  ),
                ),
              ),
              Text(
                context.digitsAr(item.reference),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.greyText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                // لو الموعد ليه أيقونة بنعرضها، لو مفيش بنعرض الصورة، ولو الاتنين مش موجودين بنعرض أيقونة افتراضية
                child: item.icon != null
                    ? Icon(item.icon, color: AppColors.primary, size: 28)
                    : item.imagePath.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          item.imagePath,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.medical_services_outlined,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.medical_services_outlined,
                        color: AppColors.primary,
                        size: 28,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(item.doctorName),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.tr(item.specialty),
                      style: TextStyle(fontSize: 13, color: AppColors.greyText),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.tr(item.clinic),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                '${context.trDate(item.date)} · ${context.trTime(item.time)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // زرار إلغاء الموعد، لما المستخدم يضغط عليه بنفتحله نافذة تأكيد الأول عشان ما يلغيش بالغلط
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () {
                // showDialog بتعرض رسالة تأكيد في نص الشاشة قبل تنفيذ الإلغاء
                showDialog(
                  context: context,
                  builder: (BuildContext dialogContext) {
                    return AlertDialog(
                      backgroundColor: AppColors.surface,
                      surfaceTintColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Text(
                        context.tr('Canceling the appointment'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      content: Text(
                        context.tr(
                          'Are you sure you want to cancel this appointment?',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.greyText,
                        ),
                      ),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () async {
                              // بنقفل نافذة التأكيد، ونمسح الموعد من القائمة برقم الحجز، ونحدث الشاشة، ونبعت إشعار إلغاء
                              Navigator.of(dialogContext).pop();
                              AppointmentsManager.appointments.removeWhere(
                                (element) =>
                                    element.reference == item.reference,
                              );
                              setState(() {});
                              await notificationService.notifyBookingCancelled(
                                name: item.doctorName,
                                specialty: item.specialty,
                                date: item.date,
                                time: item.time,
                                reference: item.reference,
                                context: mounted ? context : null,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              context.tr('OK'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                context.tr('Canceling the appointment'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // الدالة دي بتبني سطر المساعدة اللي في آخر قائمة المواعيد
  Widget _buildHelpFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      child: Row(
        children: [
          Icon(Icons.help_outline_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            context.tr('Need help with a booking? Call (202) 555-0100.'),
            style: TextStyle(fontSize: 13, color: AppColors.greyText),
          ),
        ],
      ),
    );
  }
}