import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/doctor_details/doctor_details_screen.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';

// الكلاس ده مسؤول عن عرض قائمة الدكاترة لتخصص معين وبيجيب بياناتهم من Supabase
class DoctorsListScreen extends StatefulWidget {
  // التخصص الطبي اللي المستخدم اختاره من الصفحة اللي قبلها
  final SpecialtyModel specialty;

  const DoctorsListScreen({super.key, required this.specialty});

  // ربط الشاشة بكلاس الحالة اللي بيدير البحث وجلب الدكاترة
  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

// الكلاس ده بيدير حالة صفحة قائمة الدكاترة (التاب النشط، نص البحث، وطلب البيانات من Supabase)
class _DoctorsListScreenState extends State<DoctorsListScreen> {
  // رقم العنصر النشط في شريط التنقل السفلي
  int _currentIndex = 0;

  // المتغير ده بيحتفظ بالـ Future اللي راجع من Supabase عشان نستخدمه في FutureBuilder
  late Future<List<DoctorModel>> _doctorsFuture;

  // النص اللي المستخدم بيكتبه في مربع البحث عشان نفلتر بيه الدكاترة
  String _searchQuery = '';

  // الدالة دي بتشتغل مرة واحدة أول ما الصفحة تفتح
  @override
  void initState() {
    super.initState();
    // هنا بنجيب الدكاترة التابعين للتخصص المختار من جدول doctors في Supabase
    _doctorsFuture = HospitalCatalog.fetchDoctorsBySpecialty(
      widget.specialty.specialtyId,
    );
  }

  // الدالة دي بتبني شكل الصفحة بالكامل
  @override
  Widget build(BuildContext context) {
    // Scaffold هو الهيكل الأساسي للشاشة (الشريط العلوي والمحتوى والشريط السفلي)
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
          context.tr('Doctors List'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      // SingleChildScrollView بيخلي الصفحة تتحرك لفوق وتحت لو الكروت كتيرة
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        // Column بترتب مربع البحث وشريط التخصص وقائمة الدكاترة تحت بعض
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // حقل البحث عن اسم الدكتور
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value.trim()),
              style: TextStyle(color: AppColors.darkText),
              decoration: InputDecoration(
                hintText: context.tr('Search doctor name'),
                hintStyle: TextStyle(color: AppColors.greyText),
                prefixIcon: Icon(Icons.search, color: AppColors.greyText),
                filled: true,
                fillColor: AppColors.searchBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 16),

            // شريط التخصص المختار وأيقونة الفلترة
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.searchBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.specialty.icon,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr(widget.specialty.specialtyName),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.tune, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FutureBuilder بيستنى البيانات من Supabase ويعرض تحميل أو خطأ أو قائمة الدكاترة
            FutureBuilder<List<DoctorModel>>(
              future: _doctorsFuture,
              builder: (context, snapshot) {
                // لو البيانات لسه بتتحمل من السيرفر بنعرض دائرة تحميل
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                // لو حصل خطأ في الاتصال بنعرض رسالة وزرار لإعادة المحاولة
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            context.tr('Could not load doctors'),
                            style: TextStyle(color: AppColors.greyText),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _doctorsFuture =
                                    HospitalCatalog.fetchDoctorsBySpecialty(
                                  widget.specialty.specialtyId,
                                );
                              });
                            },
                            child: Text(context.tr('Retry')),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // فلترة قائمة الدكاترة حسب الاسم بالعربي والإنجليزي
                final allDoctors = snapshot.data ?? [];
                final doctors = _searchQuery.isEmpty
                    ? allDoctors
                    : allDoctors
                        .where(
                          (d) => HospitalCatalog.matchesSearch(
                            _searchQuery,
                            [d.fullName, widget.specialty.specialtyName],
                          ),
                        )
                        .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('3 specialists · Sorted by next availability'),
                      style: TextStyle(color: AppColors.greyText, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    // حلقة تكرار بتعرض كارت لكل دكتور راجع من قاعدة البيانات
                    for (int i = 0; i < doctors.length; i++) ...[
                      _buildDoctorCard(doctors[i]),
                      if (i < doctors.length - 1) const SizedBox(height: 16),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
      // شريط التنقل السفلي للتبديل بين الرئيسية والمواعيد والخدمات والملف الشخصي
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,
        type: BottomNavigationBarType.fixed,
                // لما المستخدم يغير التاب، بنبدل الصفحة حسب الرقم اللي اختاره وبنمسح الصفحات اللي فاتت عشان ما يرجعلهاش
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

  // الدالة دي بتبني كارت الدكتور الواحد، بتعرض صورته واسمه وتخصصه وخبرته وسعره وزرار الحجز
  Widget _buildDoctorCard(DoctorModel doctor) {
    // بنجهز نص سعر الكشف علشان نمرره للترجمة ونعرضه في آخر الكارت
    final feeText = '${doctor.consultationFee.toInt()} EGP / consultation';
    // Container بيحط الكارت جوه إطار أبيض/داكن بحواف دائرية وظل خفيف
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  doctor.imagePath,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(doctor.fullName),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(widget.specialty.specialtyName),
                      style: TextStyle(fontSize: 13, color: AppColors.greyText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('${doctor.experience} of experience'),
                      style: TextStyle(fontSize: 13, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(doctor.nextAvailable),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.greenText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr(feeText),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
              ),
              // لما المستخدم يضغط على زرار Book، بننقله لصفحة تفاصيل الدكتور ونبعتله بياناته وتخصصه
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DoctorDetailsScreen(
                          doctor: doctor,
                          specialtyName: widget.specialty.specialtyName,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    context.tr('Book'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
