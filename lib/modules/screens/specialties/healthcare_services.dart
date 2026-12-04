import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import '../home/home_screen.dart';
import 'package:grand_hospital_app/modules/screens/service_details/health checkups.dart';
import 'package:grand_hospital_app/modules/screens/service_details/laboratory tests.dart';
import 'package:grand_hospital_app/modules/screens/service_details/physiotherapy.dart';
import 'package:grand_hospital_app/modules/screens/service_details/radiology & imaging.dart';
import 'package:grand_hospital_app/modules/screens/service_details/vaccination.dart';

// الصفحة دي بتعرض الخدمات الصحية المتاحة في المستشفى
class HealthcareServicesScreen extends StatefulWidget {
  const HealthcareServicesScreen({super.key});

  @override
  State<HealthcareServicesScreen> createState() =>
      _HealthcareServicesScreenState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة الخدمات الصحية
class _HealthcareServicesScreenState extends State<HealthcareServicesScreen> {
  // رقم التاب الحالي في شريط التنقل السفلي
  int _currentIndex = 2;

  // هنا بنبني شكل الصفحة والألوان
  @override
  Widget build(BuildContext context) {
    // منع الرجوع بزر الرجوع في الهاتف والاكتفاء بالتنقل عبر شريط التنقل السفلي
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,

        // الشريط العلوي للصفحة
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: false,
          title: Text(
            context.tr('Healthcare Services'),
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // محتوى الصفحة الرئيسي
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // الوصف الفرعي
                Text(
                  context.tr('Expert support for every step of your care.'),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),

                const SizedBox(height: 16),

                // مربع البحث
                TextField(
                  style: TextStyle(color: AppColors.darkText),
                  decoration: InputDecoration(
                    hintText: context.tr('Search healthcare services'),
                    hintStyle: TextStyle(
                      color: AppColors.greyText,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.greyText,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: AppColors.searchBackground,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // عنوان القسم وعدد الفئات
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('Explore our services'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    Text(
                      context.tr('5 categories'),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 1. Radiology & Imaging
                _buildServiceCard(
                  icon: Icons.center_focus_weak,
                  title: context.tr('Radiology & Imaging'),
                  subtitle: context.tr('X-ray, ultrasound, CT & MRI'),
                  priceText: context.tr('from 400 EGP'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const RadiologyImagingDetailsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // 2. Laboratory Tests
                _buildServiceCard(
                  icon: Icons.science_outlined,
                  title: context.tr('Laboratory Tests'),
                  subtitle: context.tr('Blood tests & health diagnostics'),
                  priceText: context.tr('from 150 EGP'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const LaboratoryTestsDetailsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // 3. Health Checkups
                _buildServiceCard(
                  icon: Icons.assignment_outlined,
                  title: context.tr('Health Checkups'),
                  subtitle: context.tr('Preventive screening packages'),
                  priceText: context.tr('from 800 EGP'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const HealthCheckupsDetailsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // 4. Physiotherapy
                _buildServiceCard(
                  icon: Icons.show_chart,
                  title: context.tr('Physiotherapy'),
                  subtitle: context.tr('Recovery, mobility & rehabilitation'),
                  priceText: context.tr('from 450 EGP'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const PhysiotherapyDetailsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // 5. Vaccination
                _buildServiceCard(
                  icon: Icons.vaccines_outlined,
                  title: context.tr('Vaccination'),
                  subtitle: context.tr('Routine & seasonal protection'),
                  priceText: context.tr('from 200 EGP'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VaccinationDetailsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // شريط التنقل السفلي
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
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyAppointmentsScreen(),
                  ),
                  (route) => false,
                );
                break;
              case 2:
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

  // الدالة دي بتبني كارت كل خدمة صحية وتنقل المستخدم لتفاصيلها
  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String priceText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    priceText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              context.forwardChevronIcon,
              color: AppColors.greyText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}