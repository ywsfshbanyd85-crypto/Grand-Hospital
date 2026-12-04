import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../home/home_screen.dart';
import '../doctors_list/doctors_list_1.dart';
import '../doctors_list/doctors_list_2.dart';
import '../doctors_list/doctors_list_3.dart';
import '../doctors_list/doctors_list_4.dart';
import '../doctors_list/doctors_list_5.dart';
import '../doctors_list/doctors_list_6.dart';

// الصفحة دي مسؤولة عن عرض التخصصات الطبية الموجودة في المستشفى
// استخدمنا StatefulWidget علشان نقدر ندير حالة الصفحة
// زي رقم العنصر المحدد في شريط التنقل السفلي
class MedicalSpecialtiesScreen extends StatefulWidget {
  const MedicalSpecialtiesScreen({super.key});

  @override
  // الدالة دي بتربط الصفحة بالكلاس المسؤول عن إدارة حالتها
  State<MedicalSpecialtiesScreen> createState() =>
      _MedicalSpecialtiesScreenState();
}

// الكلاس ده مسؤول عن إدارة الصفحة وبناء محتوياتها
class _MedicalSpecialtiesScreenState extends State<MedicalSpecialtiesScreen> {
  // المتغير ده بيحفظ رقم العنصر المحدد حالياً في شريط التنقل السفلي
  // القيمة 0 معناها إن أول عنصر هو المحدد
  int _currentIndex = 0;

  // عميل سوبا بيز لإرسال البيانات
  final supabase = Supabase.instance.client;

  @override
  // الدالة الأساسية اللي بنبني جواها شكل الصفحة
  Widget build(BuildContext context) {
    return Scaffold(
      // تحديد لون خلفية الصفحة من AppColors
      backgroundColor: AppColors.background,

      // الشريط العلوي للصفحة
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        centerTitle: false,

        // زر الرجوع للصفحة السابقة
        // لما المستخدم يضغط على السهم بنرجعه للصفحة اللي قبلها
        leading: IconButton(
          icon: Icon(
            context.backArrowIcon,
            color: AppColors.darkText,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان صفحة التخصصات الطبية
        title: Text(
          context.tr('Medical Specialties'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // الجزء الرئيسي اللي بيحتوي على محتويات الصفحة
      // SingleChildScrollView بيسمح للمستخدم يعمل Scroll لأعلى وأسفل
      // علشان يقدر يشوف كل التخصصات حتى لو عددها أكبر من مساحة الشاشة
      body: SingleChildScrollView(
        child: Padding(
          // بنضيف مسافة حوالين محتويات الصفحة
          padding: const EdgeInsets.all(16),

          child: Column(
            // بنخلي العناصر تبدأ من أول العمود
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // وصف بسيط بيساعد المستخدم يختار التخصص المناسب ليه
              Text(
                context.tr('Find the right specialist for your needs.'),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
              ),

              // مسافة بين الوصف ومربع البحث
              const SizedBox(height: 16),

              // مربع البحث عن التخصصات الطبية
              TextField(
                style: TextStyle(color: AppColors.darkText),
                decoration: InputDecoration(
                  // النص اللي بيظهر جوه مربع البحث قبل ما المستخدم يكتب
                  hintText: context.tr('Search specialties'),

                  hintStyle: TextStyle(color: AppColors.greyText),

                  // أيقونة البحث اللي بتظهر داخل مربع البحث
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.greyText,
                  ),

                  // بنفعل لون الخلفية لمربع البحث
                  filled: true,
                  fillColor: AppColors.searchBackground,

                  // تحديد شكل وحواف مربع البحث
                  // BorderSide.none بتخفي الإطار الخارجي لمربع البحث
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              // مسافة بين مربع البحث وقائمة التخصصات
              const SizedBox(height: 20),

              // الجزء ده بيعرض قائمة التخصصات الطبية المتاحة في المستشفى
              // كل تخصص بيظهر في بطاقة فيها أيقونة واسم ووصف وعدد الأطباء

              // 1. بطاقة تخصص الباطنة
              _buildSpecialtyCard(
                icon: Icons.medical_services_outlined,
                title: context.tr('Internal Medicine'),
                subtitle: context.tr('Adult health & ongoing care'),
                doctorsCount: context.tr('3 doctors'),

                // الدالة دي بتبعت التخصص لسوبا بيز ثم تنقل المستخدم لصفحة الدكاترة
                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 1,
                      'specialty_name': 'Internal Medicine',
                      'description': 'Adult health & ongoing care',
                    });
                  } catch (e) {
                    // في حالة كان مسجل مسبقاً أو حدث خطأ
                  }

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen1(),
                    ),
                  );
                },
              ),

              // مسافة بين بطاقة التخصص الأول والتاني
              const SizedBox(height: 12),

              // 2. بطاقة تخصص المخ والأعصاب
              _buildSpecialtyCard(
                icon: Icons.psychology_outlined,
                title: context.tr('Neurology'),
                subtitle: context.tr('Imaging & diagnostic scans'),
                doctorsCount: context.tr('3 doctors'),

                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 2,
                      'specialty_name': 'Neurology',
                      'description': 'Imaging & diagnostic scans',
                    });
                  } catch (e) {}

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen2(),
                    ),
                  );
                },
              ),

              // مسافة بين بطاقة التخصص التاني والتالت
              const SizedBox(height: 12),

              // 3. بطاقة تخصص القلب
              _buildSpecialtyCard(
                icon: Icons.monitor_heart_outlined,
                title: context.tr('Cardiology'),
                subtitle: context.tr('Heart & vascular health'),
                doctorsCount: context.tr('3 doctors'),

                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 3,
                      'specialty_name': 'Cardiology',
                      'description': 'Heart & vascular health',
                    });
                  } catch (e) {}

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen3(),
                    ),
                  );
                },
              ),

              // مسافة بين بطاقة التخصص التالت والرابع
              const SizedBox(height: 12),

              // 4. بطاقة تخصص الأطفال
              _buildSpecialtyCard(
                icon: Icons.child_care,
                title: context.tr('Pediatrics'),
                subtitle: context.tr('Care for children & teens'),
                doctorsCount: context.tr('3 doctors'),

                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 4,
                      'specialty_name': 'Pediatrics',
                      'description': 'Care for children & teens',
                    });
                  } catch (e) {}

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen4(),
                    ),
                  );
                },
              ),

              // مسافة بين بطاقة التخصص الرابع والخامس
              const SizedBox(height: 12),

              // 5. بطاقة تخصص العظام
              _buildSpecialtyCard(
                icon: Icons.healing_outlined,
                title: context.tr('Orthopedics'),
                subtitle: context.tr('Bones, joints & movement'),
                doctorsCount: context.tr('3 doctors'),

                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 5,
                      'specialty_name': 'Orthopedics',
                      'description': 'Bones, joints & movement',
                    });
                  } catch (e) {}

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen5(),
                    ),
                  );
                },
              ),

              // مسافة بين بطاقة التخصص الخامس والسادس
              const SizedBox(height: 12),

              // 6. بطاقة تخصص الجلدية
              _buildSpecialtyCard(
                icon: Icons.face_outlined,
                title: context.tr('Dermatology'),
                subtitle: context.tr('Skin, hair & nail health'),
                doctorsCount: context.tr('3 doctors'),

                onTap: () async {
                  try {
                    // إرسال الاسم والوصف فقط لسوبا بيز (بدون الأيقونة)
                    await supabase.from('medical_specialties').insert({
                      'specialty_id': 6,
                      'specialty_name': 'Dermatology',
                      'description': 'Skin, hair & nail health',
                    });
                  } catch (e) {}

                  if (!mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorsListScreen6(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // شريط التنقل السفلي اللي بيسمح للمستخدم يتنقل بين أقسام التطبيق
      // الشريط فيه أربعة أقسام رئيسية
      bottomNavigationBar: BottomNavigationBar(
        // بيحدد العنصر النشط حالياً في الشريط
        // بنستخدم المتغير _currentIndex علشان نعرف العنصر المختار
        currentIndex: _currentIndex,

        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,

        // بنخلي كل عناصر شريط التنقل ظاهرة حتى لو عددها أكتر من ثلاثة
        type: BottomNavigationBarType.fixed,

        // الدالة دي بتشتغل لما المستخدم يضغط على أي عنصر في الشريط
        onTap: (index) {
          // بنحدث رقم العنصر اللي المستخدم اختاره
          // setState بتخلي Flutter يعيد بناء الواجهة علشان يظهر التحديد الجديد
          setState(() {
            _currentIndex = index;
          });

          // بنحدد هنعمل إيه حسب رقم العنصر اللي المستخدم اختاره
          switch (index) {
            case 0:
              // الرجوع للصفحة الرئيسية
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

        // عناصر شريط التنقل السفلي
        // كل عنصر فيه أيقونة عادية وأيقونة تانية بتظهر لما نختاره
        items: [
          // عنصر الصفحة الرئيسية
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),

            // الأيقونة اللي بتظهر لما عنصر الصفحة الرئيسية يكون متحدد
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                // بنضيف خلفية خفيفة حوالين الأيقونة النشطة
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.home),
            ),
            label: context.tr('Home'),
          ),

          // عنصر المواعيد
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            // الأيقونة اللي بتظهر لما عنصر المواعيد يكون متحدد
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

          // عنصر الخدمات
          BottomNavigationBarItem(
            icon: const Icon(Icons.grid_view_outlined),
            // الأيقونة اللي بتظهر لما عنصر الخدمات يكون متحدد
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

          // عنصر الملف الشخصي
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                // خلفية خفيفة للأيقونة النشطة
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

  // الدالة دي مسؤولة عن إنشاء بطاقة التخصص الطبي
  // عملنا دالة واحدة بدل ما نكرر نفس تصميم البطاقة مع كل تخصص
  // الدالة بتستقبل بيانات التخصص وبتستخدمها في تكوين البطاقة
  Widget _buildSpecialtyCard({
    // الأيقونة الخاصة بالتخصص الطبي
    required IconData icon,

    // اسم التخصص اللي بيظهر للمستخدم
    required String title,

    // وصف بسيط للتخصص
    required String subtitle,

    // عدد الأطباء الموجودين في التخصص
    required String doctorsCount,

    // الدالة اللي بتتنفذ لما المستخدم يضغط على البطاقة
    required VoidCallback onTap,
  }) {
    // InkWell بتخلي البطاقة قابلة للضغط
    // وبتنفذ الدالة onTap لما المستخدم يضغط عليها
    return InkWell(
      onTap: onTap,

      // تحديد شكل الحواف الخاصة بتأثير الضغط على البطاقة
      borderRadius: BorderRadius.circular(16),

      child: Container(
        // بنضيف مسافة داخلية بين محتويات البطاقة وحدودها
        padding: const EdgeInsets.all(16),

        // تحديد الشكل الخارجي لبطاقة التخصص
        decoration: BoxDecoration(
          color: AppColors.surface,

          // تحديد درجة استدارة زوايا البطاقة
          borderRadius: BorderRadius.circular(16),

          // إضافة إطار خفيف حوالين البطاقة من AppColors
          border: Border.all(color: AppColors.border, width: 1),
        ),

        // بنرتب الأيقونة والبيانات والسهم جنب بعض بشكل أفقي
        child: Row(
          children: [
            // الجزء ده مسؤول عن عرض أيقونة التخصص
            Container(
              width: 56,
              height: 56,

              // تحديد لون الخلفية وشكل مربع الأيقونة
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
              ),

              // عرض أيقونة التخصص اللي بعتها للدالة
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),

            // مسافة بين مربع الأيقونة وبيانات التخصص
            const SizedBox(width: 16),

            // الجزء ده بيعرض اسم التخصص ووصفه وعدد الأطباء
            // Expanded بتخلي البيانات تاخد المساحة المتاحة جنب الأيقونة والسهم
            Expanded(
              child: Column(
                // بنخلي النصوص تبدأ من أول العمود
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // اسم التخصص الطبي
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),

                  // مسافة بسيطة بين اسم التخصص والوصف
                  const SizedBox(height: 2),

                  // الوصف الخاص بالتخصص الطبي
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.greyText,
                    ),
                  ),

                  // مسافة بين الوصف وعدد الأطباء
                  const SizedBox(height: 4),

                  // عدد الأطباء المتاحين في التخصص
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

            // سهم جانبي بيوضح إن بطاقة التخصص ممكن نضغط عليها ونفتحها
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