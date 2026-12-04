import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/Select Appointment/select_appointment_17.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// الصفحة دي مسؤولة عن عرض تفاصيل الدكتور
// استخدمنا StatefulWidget علشان نقدر ندير حالة الصفحة
class DoctorDetailsScreen17 extends StatefulWidget {
  const DoctorDetailsScreen17({super.key});

  @override
  // الدالة دي بتربط الصفحة بالكلاس المسؤول عن إدارة حالتها
  State<DoctorDetailsScreen17> createState() => _DoctorDetailsScreenState();
}

// الكلاس ده مسؤول عن إدارة الصفحة وبناء محتوياتها
class _DoctorDetailsScreenState extends State<DoctorDetailsScreen17> {
  // الدالة الأساسية اللي بنبني جواها شكل الصفحة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // لون الخلفية الأساسي للصفحة
      backgroundColor: AppColors.background,

      // SafeArea بتخلي المحتوى بعيد عن شريط الحالة اللي فوق
      body: SafeArea(
        // بنرتب أجزاء الصفحة تحت بعض
        child: Column(
          children: [
            // عرض الجزء العلوي اللي فيه عنوان الصفحة وزر الرجوع
            _buildHeader(context),

            // Expanded بتخلي المحتوى ياخد المساحة المتاحة
            Expanded(
              // بتسمح للمستخدم يعمل Scroll لو المحتوى أطول من الشاشة
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // عرض صورة الدكتور واسمه وتخصصه
                    _buildProfileSection(),
                    const SizedBox(height: 16),

                    // عرض إحصائيات الدكتور
                    _buildStatsSection(),
                    const SizedBox(height: 16),

                    // عرض نبذة مختصرة عن الدكتور
                    _buildAboutSection(),
                    const SizedBox(height: 18),

                    // عرض المؤهلات ومكان العيادة وسعر الكشف
                    _buildInfoCardSection(),
                  ],
                ),
              ),
            ),

            // عرض زر حجز الموعد أسفل الصفحة
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  // الجزء العلوي من الصفحة وزر الرجوع
  // الدالة دي بتعرض عنوان الصفحة وزر الرجوع للصفحة السابقة
  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      // تحديد ارتفاع الجزء العلوي
      height: 54,
      child: Padding(
        // بنضيف مسافة من اليمين والشمال
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            // GestureDetector بتسمح لينا نحدد وظيفة عند الضغط على العنصر
            GestureDetector(
              // لما نضغط على السهم بيرجعنا للصفحة السابقة
              onTap: () => Navigator.maybePop(context),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  context.backArrowIcon,
                  size: 20,
                  color: AppColors.darkText,
                ),
              ),
            ),
            const SizedBox(width: 8),

            // عنوان الصفحة اللي بيظهر فوق
            Text(context.tr('Doctor Details'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // قسم البيانات الأساسية للدكتور
  // الدالة دي بتعرض الصورة والاسم والتخصص وحالة استقبال المرضى
  Widget _buildProfileSection() {
    return Column(
      children: [
        // بنعرض صورة الدكتور من ملفات الصور الموجودة في المشروع
        // ClipRRect بتخلي أطراف الصورة دائرية
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            // تحديد عرض وارتفاع الصورة
            width: 112,
            height: 112,
            child: Image.asset(
              // مسار صورة الدكتور داخل المشروع
              'images/17_Victor_Michael.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // اسم الدكتور
        Text(
          context.tr('Dr. Victor Michael'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 10),

        // التخصص الطبي للدكتور
        Text(context.tr('Dermatology'),
          style: TextStyle(
            fontSize: 15,
            height: 22 / 15,
            color: AppColors.greyText,
          ),
        ),
        const SizedBox(height: 8),

        // الجزء ده بيوضح إن الدكتور بيستقبل مرضى جدد
        Container(
          width: 160,
          height: 21,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.greenBackground,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(context.tr('Accepting new patients'),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.greenText,
            ),
          ),
        ),
      ],
    );
  }

  // قسم إحصائيات الدكتور
  // هنا بنعرض عدد سنين الخبرة والتقييم وعدد المرضى
  Widget _buildStatsSection() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // كارت عدد سنين الخبرة
          Expanded(
            child: _StatCard(value: '9 years', label: 'Experience'),
          ),
          SizedBox(width: 10),

          // كارت تقييم الدكتور من المرضى
          Expanded(
            child: _StatCard(value: '4.1 / 5', label: 'Patient rating'),
          ),
          SizedBox(width: 10),

          // كارت عدد المرضى اللي الدكتور عالجهم
          Expanded(
            child: _StatCard(value: '1,400+', label: 'Patients treated'),
          ),
        ],
      ),
    );
  }

  // قسم النبذة التعريفية عن الدكتور
  // الدالة دي بتعرض نبذة مختصرة عن خبرة الدكتور وطريقة تقديم الرعاية الطبية
  Widget _buildAboutSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        // محاذاة المحتوى ناحية الشمال وفوق
        alignment: AlignmentDirectional.topStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان النبذة التعريفية
            Text(context.tr('About Dr. Victor'),
              style: TextStyle(
                fontSize: 18,
                height: 24 / 18,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 5),

            // وصف مختصر عن الدكتور والخدمات الطبية اللي بيقدمها
            Text(context.tr('Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.'),
              style: TextStyle(
                fontSize: 14,
                height: 19 / 14,
                color: AppColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // كارت المعلومات الإضافية للدكتور
  // هنا بنعرض المؤهلات العلمية ومكان العيادة وسعر الكشف
  Widget _buildInfoCardSection() {
    return Container(
      // إضافة مسافة خارجية من اليمين والشمال
      margin: const EdgeInsets.symmetric(horizontal: 20),

      // إضافة مسافات داخلية حوالين محتويات الكارت
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.searchBackground, width: 1.5),
      ),
      child: Column(
        children: [
          // عرض المؤهلات والشهادات العلمية للدكتور
          const _InfoRow(
            icon: Icons.school_outlined,
            label: 'Qualifications',
            value: 'MD · Board-certified in Dermatology',
          ),
          const SizedBox(height: 14),

          // عرض مكان العيادة داخل المستشفى
          const _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Clinic',
            value: 'Grand Hospital · Outpatient Clinic',
          ),
          const SizedBox(height: 11),

          // عرض سعر الكشف
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(
                width: 160,
                child: Text(context.tr('Consultation fee'),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),
              ),

              // قيمة الكشف
              Text(context.tr('300 EGP'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // زر حجز الموعد الموجود أسفل الصفحة
  // الدالة دي مسؤولة عن تصميم الزر وتحديد اللي هيحصل عند الضغط عليه
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        // إضافة خط فاصل بين المحتوى والجزء السفلي
        border: Border(top: BorderSide(color: AppColors.searchBackground)),
      ),
      child: SizedBox(
        // الزر بياخد عرض المساحة المتاحة بالكامل
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          // الكود اللي هيتنفذ لما المستخدم يضغط على زر الحجز
          onPressed: () async {
            try {
              final supabase = Supabase.instance.client;

              // إرسال بيانات الدكتور لسوبا بيز بالزرار فقط (بدون أيقونات)
              await supabase.from('doctors').upsert({
                'doctor_id': 17,
                'full_name': 'Dr. Victor Michael',
                'qualification': 'MD · Board-certified in Dermatology',
                'consultation_fee': 300, // سعر الكشف
                'specialty_id': 6,      // معرف تخصص الجلدية (Dermatology)
              });
            } catch (e) {
              // صامت بدون أي رسائل منبثقة
            }

            if (!context.mounted) return;

            // الانتقال لصفحة تحديد الموعد
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SelectAppointment17(),
              ),
            );
          },
          // التحكم في شكل وألوان زر الحجز
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          // النص اللي بيظهر جوه زر الحجز
          child: Text(context.tr('Book Appointment'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// كلاس تصميم كارت الإحصائيات
// استخدمناه علشان نقدر نعرض أكتر من إحصائية بنفس التصميم
// StatelessWidget مناسب هنا لأن الكارت بيعرض بيانات ومش بيدير حالة متغيرة
class _StatCard extends StatelessWidget {
  // القيمة اللي هتظهر في الكارت
  final String value;

  // اسم الإحصائية اللي هيظهر تحت القيمة
  final String label;

  // Constructor بنبعت من خلاله البيانات المطلوبة للكارت
  // required معناها إن لازم نبعت القيمتين عند إنشاء الكلاس
  const _StatCard({required this.value, required this.label});

  @override
  // الدالة دي مسؤولة عن بناء شكل كارت الإحصائيات
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        // بنخلي محتويات الكارت في المنتصف
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // عرض القيمة الأساسية للإحصائية
          Text(
            context.tr(value),
            style: TextStyle(
              fontSize: 19,
              height: 24 / 19,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 3),

          // عرض اسم الإحصائية
          Text(
            context.tr(label),
            style: TextStyle(
              fontSize: 11,
              height: 14 / 11,
              color: AppColors.greyText,
            ),
          ),
        ],
      ),
    );
  }
}

// كلاس عرض معلومات الدكتور في شكل صف
// كل صف بيحتوي على أيقونة وعنوان وتفاصيل المعلومة
class _InfoRow extends StatelessWidget {
  // الأيقونة اللي هتظهر جنب المعلومة
  final IconData icon;

  // عنوان المعلومة
  final String label;

  // تفاصيل المعلومة
  final String value;

  // Constructor بنبعت من خلاله الأيقونة والعنوان والتفاصيل
  // استخدمنا required علشان نتأكد إن كل البيانات المطلوبة موجودة
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  // الدالة دي مسؤولة عن بناء صف المعلومات
  Widget build(BuildContext context) {
    return Row(
      children: [
        // الجزء ده بيعرض الأيقونة الخاصة بالمعلومة
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),

        // Expanded بتخلي النص ياخد المساحة المتاحة
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عرض عنوان المعلومة
              Text(
                context.tr(label),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 14 / 11.5,
                  color: AppColors.greyText,
                ),
              ),
              const SizedBox(height: 3),

              // عرض تفاصيل المعلومة
              Text(
                context.tr(value),
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}