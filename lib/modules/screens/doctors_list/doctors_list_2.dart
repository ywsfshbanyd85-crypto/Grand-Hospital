import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';
import '../doctor_details/doctor_details_4.dart';
import '../doctor_details/doctor_details_5.dart';
import '../doctor_details/doctor_details_6.dart';
import '../home/home_screen.dart';

// --- شاشة قائمة أطباء المخ والأعصاب ---
// الصفحة دي مسؤولة عن عرض قائمة أطباء المخ والأعصاب
// استخدمنا StatefulWidget علشان نقدر ندير حالة الصفحة
class DoctorsListScreen2 extends StatefulWidget {
  const DoctorsListScreen2({super.key});

  @override
  // الدالة دي بتربط الصفحة بالكلاس المسؤول عن إدارة حالتها
  State<DoctorsListScreen2> createState() => _DoctorsListScreen1State();
}

// الكلاس ده مسؤول عن إدارة الصفحة وبناء محتوياتها
class _DoctorsListScreen1State extends State<DoctorsListScreen2> {
  // --- متغيرات الحالة ---
  // المتغير ده بيحدد العنصر المختار في شريط التنقل السفلي
  // 0 معناها إن أول عنصر Home هو المحدد
  int _currentIndex = 0;

  // --- بناء الواجهة ---
  // الدالة الأساسية اللي بنبني جواها شكل الصفحة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // لون الخلفية الأساسي للصفحة
      backgroundColor: AppColors.background,

      // --- شريط العنوان ---
      // الشريط العلوي للصفحة
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,

        // زر الرجوع للصفحة السابقة
        leading: IconButton(
          icon: Icon(
            context.backArrowIcon,
            color: AppColors.darkText,
            size: 20,
          ),
          // لما المستخدم يضغط على السهم بنرجعه للصفحة السابقة
          onPressed: () => Navigator.pop(context),
        ),

        // عنوان الصفحة اللي بيظهر في الشريط العلوي
        title: Text(context.tr('Doctors List'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // --- المحتوى الرئيسي ---
      // الجزء الرئيسي اللي بيحتوي على محتويات الصفحة
      body: SingleChildScrollView(
        // بنضيف مسافات حوالين المحتوى
        // والتمرير بيسمح بعرض كل المحتوى حتى لو أطول من الشاشة
        padding: const EdgeInsets.all(16.0),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- حقل البحث ---
            // مربع البحث عن الأطباء
            TextField(
              style: TextStyle(color: AppColors.darkText),
              decoration: InputDecoration(
                // النص اللي بيظهر للمستخدم قبل ما يبدأ يكتب
                hintText: context.tr('Search doctor name'),
                hintStyle: TextStyle(color: AppColors.greyText),

                // أيقونة البحث اللي بتظهر داخل مربع البحث
                prefixIcon: Icon(Icons.search, color: AppColors.greyText),

                // بنخلي خلفية مربع البحث بلون محدد
                filled: true,
                fillColor: AppColors.searchBackground,

                // تحديد شكل مربع البحث من الخارج
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),

                // تحديد المسافة الداخلية لمربع البحث
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 16),

            // --- شريط التخصص والفلترة ---
            // الجزء ده بيعرض التخصص الطبي وأيقونة الفلترة
            Row(
              children: [
                // Expanded بتخلي صندوق التخصص ياخد المساحة المتاحة
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),

                    // تحديد لون الخلفية وشكل صندوق التخصص
                    decoration: BoxDecoration(
                      color: AppColors.searchBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Row(
                      children: [
                        // أيقونة تخصص المخ والأعصاب
                        Icon(
                          Icons.psychology_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),

                        const SizedBox(width: 10),

                        // اسم التخصص الطبي اللي المستخدم بيشوفه
                        Expanded(
                          child: Text(context.tr('Neurology'),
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

                // أيقونة الفلترة اللي بتظهر جنب التخصص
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

            // عرض عدد الأطباء وطريقة ترتيبهم حسب أقرب موعد متاح
            Text(context.tr('3 specialists · Sorted by next availability'),
              style: TextStyle(color: AppColors.greyText, fontSize: 13),
            ),

            const SizedBox(height: 16),

            // --- قائمة الأطباء ---
            // قائمة الأطباء الموجودين في تخصص المخ والأعصاب
            // بنستدعي نفس الدالة لكل دكتور وبنبعتلها بياناته
            // علشان تعرض كل دكتور في كارت لوحده

            // كارت الدكتور الأول
            _buildDoctorCard(
              name: 'Dr. Shadi Kamal',
              specialty: 'Neurology',
              experience: '12 years of experience',
              time: 'Today, 10:30 AM',
              price: '400 EGP / consultation',
              imagePath: 'images/04_Shadi_Kamal.png',
              targetPage: const DoctorDetailsScreen4(),
            ),

            const SizedBox(height: 16),

            // كارت الدكتور التاني
            _buildDoctorCard(
              name: 'Dr. Andro Armia',
              specialty: 'Neurology',
              experience: '9 years of experience',
              time: 'Today, 2:00 PM',
              price: '300 EGP / consultation',
              imagePath: 'images/05_Andro_Armia.png',
              targetPage: const DoctorDetailsScreen5(),
            ),

            const SizedBox(height: 16),

            // كارت الدكتور التالت
            _buildDoctorCard(
              name: 'Dr. Wael Mamdouh',
              specialty: 'Neurology',
              experience: '15 years of experience',
              time: 'Tomorrow, 9:00 AM',
              price: '500 EGP / consultation',
              imagePath: 'images/06_Wael_Mamdouh.png',
              targetPage: const DoctorDetailsScreen6(),
            ),
          ],
        ),
      ),

      // --- شريط التنقل السفلي ---
      // شريط التنقل السفلي اللي بيسمح للمستخدم يتنقل بين أقسام التطبيق
      bottomNavigationBar: BottomNavigationBar(
        // بيحدد العنصر النشط في الشريط
        currentIndex: _currentIndex,

        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,
        type: BottomNavigationBarType.fixed,

        // الدالة دي بتشتغل لما المستخدم يضغط على أي عنصر في الشريط
        onTap: (index) {
          // بنحدث العنصر المختار ونعيد بناء الواجهة باستخدام setState
          setState(() {
            _currentIndex = index;
          });

          // بنحدد هنعمل إيه حسب العنصر اللي المستخدم اختاره
          switch (index) {
            case 0:
              // الرجوع للصفحة الرئيسية ومسح الصفحات السابقة من سجل التنقل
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
        items: [
          // عنصر الصفحة الرئيسية
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),

            // الأيقونة اللي بتظهر لما العنصر يكون متحدد
            activeIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                // خلفية خفيفة للأيقونة النشطة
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

  // --- دوال بناء عناصر الواجهة ---
  // الدالة دي مسؤولة عن إنشاء كارت الطبيب
  // عملنا دالة واحدة بدل ما نكرر نفس تصميم الكارت لكل دكتور
  // required معناها إن كل البيانات دي لازم تتبعت للدالة
  // والدالة بترجع Widget علشان تعرض كارت الطبيب
  Widget _buildDoctorCard({
    // اسم الدكتور
    required String name,

    // التخصص الطبي للدكتور
    required String specialty,

    // عدد سنين الخبرة
    required String experience,

    // أقرب موعد متاح للكشف
    required String time,

    // سعر الكشف
    required String price,

    // مسار صورة الدكتور داخل المشروع
    required String imagePath,

    // الصفحة اللي هننتقل ليها لما نضغط على زر الحجز
    required Widget targetPage,
  }) {
    return Container(
      // المسافة الداخلية بين محتويات الكارت وحدوده
      padding: const EdgeInsets.all(16),

      // تحديد الشكل الخارجي للكارت
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),

        // إضافة إطار خفيف حوالين الكارت
        border: Border.all(color: AppColors.border, width: 1.2),

        // إضافة ظل بسيط تحت الكارت
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      // محتويات كارت الطبيب
      child: Column(
        children: [
          // الجزء اللي بيعرض صورة الطبيب وبياناته
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // بنعرض صورة الدكتور من ملفات الصور الموجودة في المشروع
              // ClipRRect بتخلي أطراف الصورة دائرية
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imagePath,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(width: 12),

              // Expanded بتخلي بيانات الدكتور تاخد المساحة المتاحة جنب الصورة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم الطبيب
                    Text(
                      context.tr(name),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // التخصص الطبي للدكتور
                    Text(
                      context.tr(specialty),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.greyText,
                      ),
                    ),

                    const SizedBox(height: 2),

                    // عدد سنين الخبرة
                    Text(
                      context.tr(experience),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // خط فاصل بين بيانات الطبيب وبيانات الحجز
          Divider(height: 1, color: AppColors.border),

          const SizedBox(height: 12),

          // الجزء اللي بيعرض الموعد والسعر وزر الحجز
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // عرض موعد الكشف وسعر الاستشارة
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الموعد المتاح للكشف
                  Text(
                      context.tr(time),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.greenText,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // سعر الكشف
                  Text(
                      context.tr(price),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
              ),

              // زر حجز موعد مع الطبيب
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  // التحكم في شكل وألوان زر الحجز
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,

                    // تحديد شكل الزوايا بتاعة الزر
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),

                    elevation: 0,
                  ),

                  // الكود اللي هيتنفذ لما المستخدم يضغط على زر الحجز
                  onPressed: () {
                    // بننقل المستخدم لصفحة تفاصيل الدكتور اللي اختاره
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => targetPage),
                    );
                  },

                  // النص اللي بيظهر جوه زر الحجز
                  child: Text(context.tr('Book'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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