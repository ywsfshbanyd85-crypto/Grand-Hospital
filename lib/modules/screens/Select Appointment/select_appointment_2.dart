import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/booking_success/booking_success2.dart';

// الصفحة دي مسؤولة عن عرض صفحة اختيار موعد الكشف
// استخدمنا StatefulWidget علشان نقدر ندير حالة الصفحة
// زي التاريخ والميعاد اللي المستخدم بيختارهم
class SelectAppointment2 extends StatefulWidget {
  const SelectAppointment2({super.key});

  // الدالة دي بتربط الصفحة بالكلاس المسؤول عن إدارة حالتها
  @override
  State<SelectAppointment2> createState() => _SelectAppointmentState();
}

// الكلاس ده مسؤول عن إدارة الصفحة وبناء محتوياتها
class _SelectAppointmentState extends State<SelectAppointment2> {
  // القائمة دي فيها التواريخ المتاحة اللي المستخدم يقدر يختار منها
  // List.generate بتنشئ 7 تواريخ بداية من 2 نوفمبر 2026
  // وكل تاريخ جديد بيكون بعد التاريخ اللي قبله بيوم
  final List<DateTime> _dates = List.generate(
    7,
    (i) => DateTime(2026, 11, 2).add(Duration(days: i)),
  );

  // أسماء أيام الأسبوع المختصرة والكاملة والشهور لعرض التاريخ
  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static const _fullWeekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  // المتغير ده بيحدد رقم التاريخ اللي المستخدم اختاره
  // القيمة 0 معناها إن أول تاريخ في القائمة هو المختار
  int _selectedDateIndex = 0;

  // قائمة المواعيد المتاحة للحجز
  final List<String> _times = [
    '9:00 AM',
    '9:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '1:00 PM',
    '1:30 PM',
    '2:00 PM',
  ];

  // المتغير ده بيحدد رقم الميعاد اللي المستخدم اختاره
  // القيمة 3 معناها إن الميعاد المختار في البداية هو 10:30 AM
  int _selectedTimeIndex = 3;

  // المتغير ده بيرجع التاريخ اللي المستخدم اختاره من قائمة التواريخ
  // بنستخدم الرقم الموجود في _selectedDateIndex علشان نجيب التاريخ المناسب
  // التاريخ اللي المستخدم اختاره حالياً
  DateTime get _selectedDate => _dates[_selectedDateIndex];

  // الدالة الأساسية اللي بنبني جواها شكل الصفحة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // لون الخلفية الأساسي للصفحة
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,

        // إلغاء الظل الموجود تحت الشريط العلوي
        elevation: 0,
        scrolledUnderElevation: 0,

        // إلغاء المسافة الإضافية قبل عنوان الصفحة
        titleSpacing: 0,

        // زر الرجوع للصفحة السابقة
        leading: IconButton(
          icon: Icon(
            context.backChevronIcon,
            color: AppColors.darkText,
            size: 28,
          ),

          // لما المستخدم يضغط على السهم بنرجعه للصفحة السابقة
          onPressed: () => Navigator.maybePop(context),
        ),

        // عنوان الصفحة اللي بيظهر في الشريط العلوي
        title: Text(
          context.tr('Select Appointment'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
      ),

      // الجزء الرئيسي اللي بيحتوي على محتويات الصفحة
      body: SingleChildScrollView(
        // بنضيف مسافة حوالين محتويات الصفحة
        padding: const EdgeInsets.all(20),
        child: Column(
          // بنخلي العناصر تبدأ من ناحية الشمال
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عرض كارت الدكتور اللي المستخدم هيحجز عنده
            _buildDoctorCard(),

            // إضافة مسافة بين كارت الدكتور واختيار التاريخ
            const SizedBox(height: 24),

            // عرض الجزء المسؤول عن اختيار تاريخ الكشف
            _buildDateSection(),

            // إضافة مسافة بين اختيار التاريخ والمواعيد
            const SizedBox(height: 24),

            // عرض الجزء المسؤول عن اختيار ميعاد الكشف
            _buildTimeSection(),

            // إضافة مسافة قبل عرض ملخص الزيارة
            const SizedBox(height: 24),

            // عرض ملخص التاريخ والميعاد اللي المستخدم اختارهم
            _buildSelectedVisit(),
          ],
        ),
      ),

      // الجزء السفلي اللي بيحتوي على زر الاستمرار
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // الدالة دي مسؤولة عن إنشاء كارت الدكتور
  // عملناها في دالة منفصلة علشان ننظم الكود ونفصل تصميم الكارت عن الصفحة الرئيسية
  Widget _buildDoctorCard() {
    return Container(
      // المسافة الداخلية بين محتويات الكارت وحدوده
      padding: const EdgeInsets.all(14),

      // تحديد الشكل الخارجي للكارت
      decoration: BoxDecoration(
        // لون خلفية الكارت
        color: AppColors.surface,

        // تحديد درجة تدوير زوايا الكارت
        borderRadius: BorderRadius.circular(14),

        // إضافة إطار خفيف حوالين الكارت
        border: Border.all(color: AppColors.border),
      ),

      // ترتيب صورة الدكتور وبياناته جنب بعض
      child: Row(
        children: [
          // الجزء المسؤول عن عرض صورة الدكتور
          ClipRRect(
            // بنخلي أطراف الصورة دائرية
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'images/02_Dina_Abdel_Fattah.png',

              // تحديد عرض الصورة
              width: 56,

              // تحديد ارتفاع الصورة
              height: 56,

              // بنخلي الصورة تملأ المساحة المحددة ليها
              fit: BoxFit.cover,
            ),
          ),

          // المسافة بين صورة الدكتور والبيانات
          const SizedBox(width: 14),

          // الجزء ده بيعرض بيانات الدكتور بشكل رأسي
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // اسم الدكتور
              Text(
                context.tr('Dr. Dina Abdel Fattah'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),

              // مسافة بين اسم الدكتور والتخصص
              const SizedBox(height: 4),

              // التخصص الطبي للدكتور
              Text(
                context.tr('Internal Medicine'),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
              ),

              // مسافة بين التخصص وسعر الكشف
              const SizedBox(height: 4),

              // سعر الكشف ونوع الاستشارة
              Text(
                context.tr('300 EGP · In-person consultation'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // الدالة دي مسؤولة عن إنشاء الجزء الخاص باختيار تاريخ الكشف
  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // عنوان الجزء الخاص باختيار التاريخ
        Text(
          context.tr('Choose a date'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),

        // مسافة بين العنوان وشريط عرض الشهر
        const SizedBox(height: 14),

        // الجزء ده بيعرض الشهر والسنة مع أسهم التنقل
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // أيقونة السهم الشمال
            Icon(context.backChevronIcon, color: AppColors.primary, size: 20),

            // عرض اسم الشهر والسنة حسب التاريخ المختار
            // بنطرح 1 من رقم الشهر علشان نجيب اسمه من قائمة الشهور
            Text(
              context.trMonthYear(_selectedDate),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),

            // أيقونة السهم اليمين
            Icon(
              context.forwardChevronIcon,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),

        // مسافة بين الشهر وقائمة التواريخ
        const SizedBox(height: 14),

        // تحديد مساحة عرض قائمة التواريخ
        SizedBox(
          height: 92,

          // قائمة التواريخ اللي المستخدم يقدر يتنقل بينها بشكل أفقي
          child: ListView.separated(
            // اتجاه عرض العناصر من اليمين للشمال بشكل أفقي
            scrollDirection: Axis.horizontal,

            // عدد العناصر اللي هتظهر في القائمة حسب عدد التواريخ
            itemCount: _dates.length,

            // المسافة الفاصلة بين كل تاريخ والتاني
            separatorBuilder: (_, __) => const SizedBox(width: 8),

            // الدالة دي بتبني كل عنصر في قائمة التواريخ
            itemBuilder: (context, index) {
              // بنجيب التاريخ الحالي حسب رقم العنصر في القائمة
              final date = _dates[index];

              // بنحدد هل التاريخ الحالي هو نفس التاريخ اللي المستخدم اختاره
              final isSelected = index == _selectedDateIndex;

              // GestureDetector بيسمح لينا نعرف لما المستخدم يضغط على التاريخ
              return GestureDetector(
                // لما المستخدم يضغط على تاريخ بنحدث رقم التاريخ المختار
                // و setState بتعيد بناء الصفحة علشان يظهر التحديد الجديد
                onTap: () => setState(() => _selectedDateIndex = index),
                child: Container(
                  // تحديد عرض كل عنصر في قائمة التواريخ
                  width: 62,

                  // تحديد شكل وألوان عنصر التاريخ
                  decoration: BoxDecoration(
                    // لو التاريخ متحدد بياخد اللون الأساسي
                    // ولو مش متحدد بياخد لون خلفية البحث
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.searchBackground,

                    // تحديد درجة تدوير زوايا العنصر
                    borderRadius: BorderRadius.circular(14),
                  ),

                  // ترتيب اسم اليوم ورقم التاريخ بشكل رأسي
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // عرض اسم اليوم بشكل مختصر
                      // بنستخدم weekday علشان نعرف رقم اليوم ونجيب اسمه من القائمة
                      Text(
                        context.tr(_weekDays[date.weekday - 1]),
                        style: TextStyle(
                          fontSize: 13,

                          // لون اسم اليوم بيتغير حسب إذا كان التاريخ متحدد أو لا
                          color: isSelected ? Colors.white : AppColors.greyText,
                        ),
                      ),

                      // مسافة بين اسم اليوم ورقم التاريخ
                      const SizedBox(height: 6),

                      // عرض رقم اليوم
                      // padLeft بتضيف صفر على الشمال لو الرقم خانة واحدة
                      Text(
                        context.digitsAr(date.day.toString().padLeft(2, '0')),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,

                          // لون رقم التاريخ بيتغير حسب إذا كان متحدد أو لا
                          color: isSelected ? Colors.white : AppColors.darkText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // الدالة دي مسؤولة عن عرض المواعيد المتاحة للكشف
  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // عنوان الجزء الخاص بالمواعيد المتاحة
        Text(
          context.tr('Available times'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),

        // مسافة بين العنوان والتاريخ المختار
        const SizedBox(height: 8),

        // عرض اليوم والتاريخ المختار ووقت المستشفى المحلي
        // البيانات دي بتتغير حسب التاريخ اللي المستخدم بيختاره
        Text(
          context.trSelectedDayHeader(_selectedDate),
          style: TextStyle(fontSize: 13, color: AppColors.greyText),
        ),

        // مسافة بين التاريخ وقائمة المواعيد
        const SizedBox(height: 14),

        // إنشاء شبكة لعرض مواعيد الكشف المتاحة
        GridView.builder(
          // بنخلي الشبكة تاخد المساحة اللي محتاجاها حسب عدد العناصر
          shrinkWrap: true,

          // منع التمرير داخل الشبكة لأن التمرير موجود في الصفحة الرئيسية
          physics: const NeverScrollableScrollPhysics(),

          // عدد المواعيد اللي هتظهر في الشبكة
          itemCount: _times.length,

          // تحديد طريقة ترتيب المواعيد داخل الشبكة
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            // عرض 3 مواعيد في كل صف
            crossAxisCount: 3,

            // المسافة الرأسية بين الصفوف
            mainAxisSpacing: 10,

            // المسافة الأفقية بين الأعمدة
            crossAxisSpacing: 10,

            // تحديد ارتفاع كل ميعاد
            mainAxisExtent: 48,
          ),

          // الدالة دي بتبني كل ميعاد موجود في الشبكة
          itemBuilder: (context, index) {
            // بنحدد هل الميعاد الحالي هو الميعاد اللي المستخدم اختاره
            final isSelected = index == _selectedTimeIndex;

            // GestureDetector بيسمح للمستخدم يختار الميعاد بالضغط عليه
            return GestureDetector(
              // لما المستخدم يضغط على ميعاد بنحدث رقم الميعاد المختار
              // setState بتعيد بناء الصفحة علشان يظهر الميعاد الجديد
              onTap: () => setState(() => _selectedTimeIndex = index),
              child: Container(
                // بنخلي النص الموجود جوه الميعاد في المنتصف
                alignment: Alignment.center,

                // تحديد شكل وألوان الميعاد
                decoration: BoxDecoration(
                  // الميعاد المختار بياخد اللون الأساسي وباقي المواعيد بتاخد لون السطح
                  color: isSelected ? AppColors.primary : AppColors.surface,

                  // تحديد درجة تدوير زوايا الميعاد
                  borderRadius: BorderRadius.circular(12),

                  // إضافة إطار للميعاد وتغيير لونه حسب إذا كان متحدد أو لا
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),

                // عرض وقت الكشف داخل العنصر
                child: Text(
                  context.trTime(_times[index]),
                  style: TextStyle(
                    fontSize: 15,

                    // لون الوقت بيتغير حسب إذا كان الميعاد متحدد أو لا
                    color: isSelected ? Colors.white : AppColors.darkText,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // الدالة دي مسؤولة عن عرض ملخص الزيارة اللي المستخدم اختارها
  Widget _buildSelectedVisit() {
    // بنجيب اسم الشهر المختار بشكل مختصر مكون من أول 3 حروف

    // بنجيب اسم اليوم المختار بشكل مختصر

    return Container(
      // بنخلي عرض صندوق ملخص الزيارة ياخد عرض الصفحة بالكامل
      width: double.infinity,

      // المسافة الداخلية بين محتويات الصندوق وحدوده
      padding: const EdgeInsets.all(18),

      // تحديد شكل وألوان صندوق ملخص الزيارة
      decoration: BoxDecoration(
        // لون خلفية الصندوق
        color: AppColors.cardBackground,

        // تحديد درجة تدوير الزوايا
        borderRadius: BorderRadius.circular(14),

        // إضافة إطار خفيف حوالين الصندوق
        border: Border.all(color: AppColors.border),
      ),

      // ترتيب محتويات ملخص الزيارة بشكل رأسي
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان الجزء الخاص بملخص الزيارة
          Text(
            context.tr('Your selected visit'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),

          // مسافة بين العنوان والتاريخ والميعاد
          const SizedBox(height: 12),

          // عرض اليوم والشهر والتاريخ والسنة والميعاد اللي المستخدم اختارهم
          // البيانات دي بتتحدث تلقائيًا حسب اختيارات المستخدم
          Text(
            context.trSelectedVisitSummary(
              _selectedDate,
              _times[_selectedTimeIndex],
            ),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),

          // مسافة بين بيانات الموعد ومدة الكشف
          const SizedBox(height: 12),

          // عرض مدة الاستشارة ومكان الكشف
          Text(
            context.tr('30-minute consultation · Outpatient Clinic'),
            style: TextStyle(fontSize: 13, color: AppColors.greyText),
          ),
        ],
      ),
    );
  }

  // الدالة دي مسؤولة عن إنشاء الجزء السفلي اللي فيه زر الاستمرار
  Widget _buildBottomBar() {
    return Container(
      // تحديد المسافات الداخلية حوالين الزر
      // بنحدد المسافة من الشمال واليمين وفوق وتحت بشكل منفصل
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),

      // تحديد خلفية الجزء السفلي
      decoration: BoxDecoration(color: AppColors.surface),

      // تحديد المساحة اللي هيظهر جواها الزر
      child: SizedBox(
        // تحديد ارتفاع الزر
        height: 54,

        // إنشاء زر الاستمرار
        child: ElevatedButton(
          // الكود اللي بيتنفذ لما المستخدم يضغط على زر Continue
          onPressed: () {
            // تجهيز التاريخ بالنسق الكامل المناسب للتصميم (مثل: Monday, November 2, 2026)
            final dayName = _fullWeekDays[_selectedDate.weekday - 1];
            final monthName = _months[_selectedDate.month - 1];
            final formattedDate =
                '$dayName, $monthName ${_selectedDate.day}, ${_selectedDate.year}';

            // الوقت المختار
            final formattedTime = _times[_selectedTimeIndex];

            // الانتقال لصفحة التأكيد مع إرسال التاريخ والوقت
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const BookingSuccessScreen2(),
                settings: RouteSettings(
                  arguments: {'date': formattedDate, 'time': formattedTime},
                ),
              ),
            );
          },

          // التحكم في شكل وألوان زر الاستمرار
          style: ElevatedButton.styleFrom(
            // لون خلفية الزر
            backgroundColor: AppColors.primary,

            // لون النص الموجود جوه الزر
            foregroundColor: Colors.white,

            // إلغاء الظل الموجود تحت الزر
            elevation: 0,

            // تحديد شكل الزوايا بتاعة الزر
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),

          // النص اللي بيظهر جوه الزر
          child: Text(
            context.tr('Continue'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
