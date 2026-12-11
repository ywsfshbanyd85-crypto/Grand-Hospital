import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/service_details/service_details_screen.dart';

// الكلاس ده مسؤول عن صفحة الخدمات الصحية المتاحة من جدول services في Supabase
class HealthcareServicesScreen extends StatefulWidget {
  const HealthcareServicesScreen({super.key});

  // ربط الصفحة بكلاس الحالة بتاعها
  @override
  State<HealthcareServicesScreen> createState() =>
      _HealthcareServicesScreenState();
}

// الكلاس ده بيدير حالة صفحة الخدمات الصحية (التاب النشط، البحث، وطلب البيانات من Supabase)
class _HealthcareServicesScreenState extends State<HealthcareServicesScreen> {
  // رقم التاب النشط في شريط التنقل السفلي (2 معناها تاب الخدمات)
  int _currentIndex = 2;
  // المتغير ده بيحفظ الـ Future بتاع الخدمات اللي راجع من Supabase
  late Future<List<ServiceModel>> _servicesFuture;
  // النص اللي المستخدم بيكتبه في مربع البحث لفلترة الخدمات
  String _searchQuery = '';

  // الدالة دي بتشتغل أول ما الصفحة تفتح
  @override
  void initState() {
    super.initState();
    // جلب كل الخدمات الطبية من جدول services في Supabase
    _servicesFuture = HospitalCatalog.fetchServices();
  }

  // الدالة دي بتبني واجهة صفحة الخدمات الصحية
  @override
  Widget build(BuildContext context) {
    // PopScope بتمنع الرجوع بزر الموبايل لأن التنقل هنا من الشريط السفلي
    return PopScope(
      canPop: false,
      // Scaffold هو الهيكل الأساسي للشاشة
      child: Scaffold(
        backgroundColor: AppColors.background,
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
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Expert support for every step of your care.'),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),
                const SizedBox(height: 16),

                // مربع البحث عن الخدمات
                TextField(
                  onChanged: (value) =>
                      setState(() => _searchQuery = value.trim()),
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

                // FutureBuilder بيستنى الخدمات من Supabase ويعرض تحميل أو خطأ أو الكروت
                FutureBuilder<List<ServiceModel>>(
                  future: _servicesFuture,
                  builder: (context, snapshot) {
                    // لو البيانات لسه بتتحمل بنعرض دائرة التحميل
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    // لو حصل خطأ في الاتصال بنعرض رسالة وزرار إعادة المحاولة
                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            children: [
                              Text(
                                context.tr('Could not load services'),
                                style: TextStyle(color: AppColors.greyText),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _servicesFuture =
                                        HospitalCatalog.fetchServices();
                                  });
                                },
                                child: Text(context.tr('Retry')),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // فلترة الخدمات حسب الاسم أو الوصف بالعربي والإنجليزي
                    final allServices = snapshot.data ?? [];
                    final services = _searchQuery.isEmpty
                        ? allServices
                        : allServices
                            .where(
                              (s) => HospitalCatalog.matchesSearch(
                                _searchQuery,
                                [s.serviceName, s.shortSubtitle, s.description],
                              ),
                            )
                            .toList();

                    return Column(
                      children: [
                        // حلقة تكرار بتبني كارت لكل خدمة وتنقله لتفاصيلها لما يضغط عليها
                        for (int i = 0; i < services.length; i++) ...[
                          _buildServiceCard(
                            icon: services[i].icon,
                            title: context.tr(services[i].serviceName),
                            subtitle: context.tr(services[i].shortSubtitle),
                            priceText: context.tr(services[i].priceLabel),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ServiceDetailsScreen(
                                    service: services[i],
                                  ),
                                ),
                              );
                            },
                          ),
                          if (i < services.length - 1)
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
          // لما المستخدم يضغط على أي تاب في الشريط السفلي، بننقله للصفحة المناسبة (ما عدا تاب الخدمات لأنه مفتوح حالياً)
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

  // الدالة دي بتبني كارت الخدمة الطبية (الأيقونة والاسم والوصف المختصر والسعر وسهم الدخول)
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
