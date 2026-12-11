import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/doctors_list/doctors_list_screen.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';

// الكلاس ده مسؤول عن صفحة عرض كل التخصصات الطبية اللي بتيجي من Supabase
class MedicalSpecialtiesScreen extends StatefulWidget {
  const MedicalSpecialtiesScreen({super.key});

  // ربط الصفحة بكلاس الحالة بتاعها
  @override
  State<MedicalSpecialtiesScreen> createState() =>
      _MedicalSpecialtiesScreenState();
}

// الكلاس ده بيدير حالة صفحة التخصصات (التاب النشط، البحث، وطلب البيانات من Supabase)
class _MedicalSpecialtiesScreenState extends State<MedicalSpecialtiesScreen> {
  // رقم التاب النشط في شريط التنقل السفلي
  int _currentIndex = 0;
  // المتغير ده بيحفظ الـ Future بتاع التخصصات اللي راجع من Supabase
  late Future<List<SpecialtyModel>> _specialtiesFuture;
  // النص اللي المستخدم بيكتبه في مربع البحث لفلترة التخصصات
  String _searchQuery = '';

  // الدالة دي بتشتغل أول ما الصفحة تفتح
  @override
  void initState() {
    super.initState();
    // جلب كل التخصصات الطبية من جدول medical_specialties في Supabase
    _specialtiesFuture = HospitalCatalog.fetchSpecialties();
  }

  // الدالة دي بتبني واجهة صفحة التخصصات الطبية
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
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            context.backArrowIcon,
            color: AppColors.darkText,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr('Medical Specialties'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Find the right specialist for your needs.'),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
              ),
              const SizedBox(height: 16),

              // مربع البحث عن التخصصات الطبية
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value.trim()),
                style: TextStyle(color: AppColors.darkText),
                decoration: InputDecoration(
                  hintText: context.tr('Search specialties'),
                  hintStyle: TextStyle(color: AppColors.greyText),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.greyText,
                  ),
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // FutureBuilder بيستنى التخصصات من Supabase ويعرض تحميل أو خطأ أو الكروت
              FutureBuilder<List<SpecialtyModel>>(
                future: _specialtiesFuture,
                builder: (context, snapshot) {
                  // لو البيانات لسه بتتحمل بنعرض دائرة التحميل
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  // لو حصل خطأ في جلب التخصصات بنعرض رسالة وزرار إعادة المحاولة
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Column(
                          children: [
                            Text(
                              context.tr('Could not load specialties'),
                              style: TextStyle(color: AppColors.greyText),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _specialtiesFuture =
                                      HospitalCatalog.fetchSpecialties();
                                });
                              },
                              child: Text(context.tr('Retry')),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // فلترة التخصصات حسب الاسم أو الوصف بالعربي والإنجليزي
                  final allSpecialties = snapshot.data ?? [];
                  final specialties = _searchQuery.isEmpty
                      ? allSpecialties
                      : allSpecialties
                          .where(
                            (s) => HospitalCatalog.matchesSearch(
                              _searchQuery,
                              [s.specialtyName, s.description],
                            ),
                          )
                          .toList();

                  return Column(
                    children: [
                      // حلقة تكرار بتبني كارت لكل تخصص طبي وتنقله لقائمة دكاترته لما يضغط عليه
                      for (int i = 0; i < specialties.length; i++) ...[
                        _buildSpecialtyCard(
                          icon: specialties[i].icon,
                          title: context.tr(specialties[i].specialtyName),
                          subtitle: context.tr(specialties[i].description),
                          doctorsCount: context.tr(
                            specialties[i].doctorsCountLabel,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DoctorsListScreen(
                                  specialty: specialties[i],
                                ),
                              ),
                            );
                          },
                        ),
                        if (i < specialties.length - 1)
                          const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,
        type: BottomNavigationBarType.fixed,
        // لما المستخدم يضغط على أي تاب في الشريط السفلي، بننقله للصفحة المناسبة ونمسح الصفحات اللي قبلها
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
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
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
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
    );
  }

  // الدالة دي بتبني كارت التخصص الطبي (الأيقونة والاسم والوصف وعدد الأطباء وسهم الدخول)
  Widget _buildSpecialtyCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String doctorsCount,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctorsCount,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              context.forwardChevronIcon,
              color: AppColors.greyText,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
