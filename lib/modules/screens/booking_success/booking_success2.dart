import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/my appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/my appointments/appointments_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// الصفحة دي مسؤولة عن عرض رسالة تأكيد الحجز بعد ما المريض يختار ميعاد الكشف
// استخدمنا StatefulWidget علشان نقدر نتحكم في الأنيميشن الموجود في الصفحة
class BookingSuccessScreen2 extends StatefulWidget {
  const BookingSuccessScreen2({super.key});

  @override
  // الدالة دي بتربط الصفحة بالكلاس المسؤول عن إدارة حالتها
  State<BookingSuccessScreen2> createState() => _BookingSuccessScreenState();
}

// الكلاس ده مسؤول عن إدارة الصفحة وتشغيل الأنيميشن
// استخدمنا SingleTickerProviderStateMixin علشان نقدر نشغل AnimationController
class _BookingSuccessScreenState extends State<BookingSuccessScreen2>
    with SingleTickerProviderStateMixin {
  // المتغيرات دي مسؤولة عن التحكم في الأنيميشن
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // متغيرات إضافية لتثبيت رقم الحجز وحفظه تلقائياً مرة واحدة فقط
  late String _bookingRef;
  bool _isSaved = false;

  @override
  // الدالة دي بتشتغل أول ما الصفحة تفتح
  void initState() {
    super.initState();

    // تثبيت رقم الحجز عشوائي من البداية
    _bookingRef = _generateBookingReference();

    // بنجهز الـ Controller اللي بيتحكم في الأنيميشن ومدته 1500 مللي ثانية
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // أنيميشن تكبير الأيقونة من حجم صفر لحجم 1.20
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.20).animate(
      CurvedAnimation(
        parent: _controller,
        // المنحنى ده بيخلي حركة التكبير مرنة وفيها ارتداد بسيط
        curve: Curves.elasticOut,
      ),
    );

    // أنيميشن ظهور الأيقونة بشكل تدريجي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        // الأنيميشن ده بيشتغل خلال أول نص مدة الحركة
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // بنشغل الأنيميشن أول ما الصفحة تفتح
    _controller.forward();
  }

  // دالة لحفظ الموعد في جدول appointments في سوبا بيز
  Future<void> _saveAppointmentToSupabase(
    String bookedDate,
    String bookedTime,
  ) async {
    try {
      final supabase = Supabase.instance.client;

      // جلب رقم المريض المسجل من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final patientId = prefs.getInt('patient_id');

      // التأكد من وجود رقم المريض
      if (patientId == null) {
        throw Exception('Patient ID not found. Please login again.');
      }

      debugPrint('Doctor Appointment Patient ID: $patientId');

      // تاريخ اليوم بصيغة YYYY-MM-DD المقبولة في قاعدة البيانات
      final formattedDate = DateTime.now().toIso8601String().split('T').first;

      // إدراج الموعد في جدول appointments في Supabase
      final response = await supabase.from('appointments').insert({
        'patient_id': patientId,
        'doctor_id': 2, // معرف الدكتور (د. دينا عبد الفتاح)
        'appointment_date': formattedDate,
        'start_time': '10:30:00',
        'end_time': '11:00:00',
        'status': 'Confirmed',
      }).select().single();

      debugPrint('Doctor Appointment saved successfully!');
      debugPrint('Booking Data: $response');

      // بنبعت إشعار للمريض بتأكيد حجز الموعد
      await notificationService.notifyDoctorBooking(
        doctorName: 'Dr. Dina Abdel Fattah',
        specialty: 'Internal Medicine',
        date: bookedDate,
        time: bookedTime,
        reference: _bookingRef,
        context: mounted ? context : null,
      );
    } catch (e, stackTrace) {
      debugPrint('Doctor Appointment Booking Error: $e');
      debugPrint('Stack Trace: $stackTrace');

      // لو حصل خطأ أثناء الحفظ بنعرض رسالة تنبيه للمريض
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${context.tr('Booking could not be saved')}: $e',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // الدالة دي بتشتغل بعد تجهيز الصفحة علشان نحفظ الحجز مرة واحدة
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // حفظ الحجز تلقائياً في قائمة المواعيد أول ما الصفحة تفتح وبدون تكرار
    if (!_isSaved) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
          {};
      final String bookedDate = args['date'] ?? 'Monday, November 2, 2026';
      final String bookedTime = args['time'] ?? '10:30 AM';

      // 1. الحفظ المحلي في التطبيق
      AppointmentsManager.addAppointment(
        AppointmentModel(
          reference: _bookingRef,
          doctorName: 'Dr. Dina Abdel Fattah',
          specialty: 'Internal Medicine',
          clinic: 'Grand Hospital · Outpatient Clinic',
          imagePath: 'images/02_Dina_Abdel_Fattah.png',
          date: bookedDate,
          time: bookedTime,
        ),
      );

      // 2. الحفظ في سوبا بيز (Supabase)
      _saveAppointmentToSupabase(bookedDate, bookedTime);

      _isSaved = true;
    }
  }

  @override
  // الدالة دي بتتنفذ لما الصفحة تتقفل
  void dispose() {
    // بنتخلص من الـ Controller علشان ننضف الذاكرة
    _controller.dispose();
    super.dispose();
  }

  // الدالة دي بتولد رقم حجز عشوائي مكون من 5 أرقام
  String _generateBookingReference() {
    // بنجهز أداة توليد الأرقام العشوائية
    final random = Random();

    // بنولد رقم عشوائي من 10000 لحد 99999
    int code = 10000 + random.nextInt(90000);

    // بنضيف GH قبل الرقم علشان يبقى بالشكل ده GH-12345
    return 'GH-$code';
  }

  @override
  // الدالة الأساسية اللي بنبني جواها شكل الصفحة ومحتوياتها
  Widget build(BuildContext context) {
    // بنستقبل التاريخ والوقت اللي المريض اختارهم من الصفحة اللي قبلها
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
        {};

    // بنجيب تاريخ الحجز ولو مفيش تاريخ بنستخدم التاريخ الافتراضي
    final String bookedDate = args['date'] ?? 'Monday, November 2, 2026';

    // بنجيب وقت الحجز ولو مفيش وقت بنستخدم الوقت الافتراضي
    final String bookedTime = args['time'] ?? '10:30 AM';

    // بنستخدم رقم الحجز الثابت اللي ولّدناه في الـ initState
    final String bookingRef = _bookingRef;

    // PopScope بتتحكم في إمكانية الرجوع من الصفحة
    return PopScope(
      // بنمنع الرجوع بزرار الموبايل
      canPop: false,

      // Scaffold هو الهيكل الأساسي اللي بنبني جواه الصفحة
      child: Scaffold(
        backgroundColor: AppColors.background,

        // الجزء العلوي من الصفحة اللي بيعرض عنوان تأكيد الحجز
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          elevation: 0,
          scrolledUnderElevation: 0,

          // بنلغي ظهور سهم الرجوع الموجود بشكل تلقائي
          automaticallyImplyLeading: false,

          title: Text(
            context.tr('Booking Success'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ),

        // الجزء الرئيسي من الصفحة
        // SingleChildScrollView بتسمح بالتمرير لو المحتوى أكبر من مساحة الشاشة
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

          // Column بترتب العناصر الموجودة في الصفحة تحت بعضها
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // أيقونة الصح مع أنيميشن التكبير والظهور التدريجي
              ScaleTransition(
                // بنربط حركة التكبير بالأنيميشن اللي جهزناه فوق
                scale: _scaleAnimation,

                child: FadeTransition(
                  // بنربط ظهور الأيقونة بالأنيميشن الخاص بالشفافية
                  opacity: _fadeAnimation,

                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      // بنخلي خلفية الأيقونة بلون التطبيق مع شفافية بسيطة
                      color: AppColors.primary.withValues(alpha: 0.1),

                      // بنخلي شكل الخلفية دائري
                      shape: BoxShape.circle,
                    ),

                    // أيقونة الصح اللي بتوضح إن الحجز تم بنجاح
                    child: Icon(
                      Icons.check,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // الرسالة الرئيسية اللي بتظهر بعد نجاح الحجز
              Text(
                context.tr("You're booked"),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),

              const SizedBox(height: 8),

              // رسالة بتأكد للمريض إن الحجز تم بنجاح
              Text(
                context.tr(
                  'Your appointment is confirmed. We look forward to seeing you.',
                ),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // الكارت الرئيسي اللي بيجمع كل تفاصيل الحجز
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,

                  // بنخلي حواف الكارت دائرية
                  borderRadius: BorderRadius.circular(16),

                  // بنضيف إطار خفيف حوالين الكارت
                  border: Border.all(color: AppColors.border),

                  // بنضيف ظل بسيط للكارت
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                // Column علشان نرتب تفاصيل الحجز تحت بعضها
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الجزء الأول: رقم الحجز
                    Text(
                      context.tr('BOOKING REFERENCE'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.greyText,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // بنعرض رقم الحجز اللي اتولد بشكل عشوائي
                    Text(
                      context.digitsAr(bookingRef),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),

                    // خط فاصل بين رقم الحجز وباقي التفاصيل
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: AppColors.border),
                    ),

                    // الجزء التاني: بيانات الدكتور
                    Row(
                      children: [
                        // بنعرض صورة الدكتور وبنخلي أطرافها دائرية
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'images/02_Dina_Abdel_Fattah.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Expanded بتخلي بيانات الدكتور تاخد المساحة المتاحة
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // اسم الدكتور
                              Text(
                                context.tr('Dr. Dina Abdel Fattah'),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                              ),

                              const SizedBox(height: 2),

                              // التخصص الطبي للدكتور
                              Text(
                                context.tr('Internal Medicine'),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.greyText,
                                ),
                              ),

                              const SizedBox(height: 2),

                              // سعر الكشف
                              Text(
                                context.tr('300 EGP consultation'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // الجزء التالت: تاريخ الحجز
                    Row(
                      children: [
                        // Container بنستخدمه علشان نحط أيقونة التقويم داخل خلفية
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),

                          // أيقونة التقويم اللي بتوضح إن البيانات دي خاصة بالتاريخ
                          child: Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Column علشان نعرض عنوان الموعد والتاريخ تحته
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // عنوان الجزء الخاص بموعد الحجز
                            Text(
                              context.tr('Appointment'),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyText,
                              ),
                            ),

                            const SizedBox(height: 2),

                            // بنعرض التاريخ اللي المريض اختاره من الصفحة السابقة
                            Text(
                              context.trDate(bookedDate),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // الجزء الرابع: وقت الحجز
                    Row(
                      children: [
                        // Container بنحط جواه أيقونة الساعة
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),

                          // أيقونة الساعة اللي بتوضح وقت الحجز
                          child: Icon(
                            Icons.access_time_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Column لعرض عنوان الوقت والميعاد تحته
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // عنوان الجزء الخاص بالوقت
                            Text(
                              context.tr('Time'),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyText,
                              ),
                            ),

                            const SizedBox(height: 2),

                            // بنعرض الوقت اللي المريض اختاره ومعاه مدة الكشف
                            Text(
                              '${context.trTime(bookedTime)} · ${context.tr("30 minutes")}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // الجزء الخامس: مكان الكشف
                    Row(
                      children: [
                        // Container بنحط جواه أيقونة المكان
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),

                          // أيقونة بتوضح إن البيانات دي خاصة بمكان الكشف
                          child: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Column علشان نعرض عنوان المكان وتفاصيله
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // عنوان الجزء الخاص بالمكان
                            Text(
                              context.tr('Location'),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyText,
                              ),
                            ),

                            const SizedBox(height: 2),

                            // اسم المستشفى ومكان العيادة والدور
                            Text(
                              context.tr(
                                'Grand Hospital\nOutpatient Clinic · Floor 2',
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),

        // الجزء السفلي الثابت اللي فيه أزرار التعامل مع الحجز
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: AppColors.surface,

            // بنضيف خط فاصل بسيط بين الأزرار ومحتوى الصفحة
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.5),
            ),
          ),

          // Column علشان نحط الزرين تحت بعض
          child: Column(
            // بنخلي ارتفاع الـ Column على قد المحتوى الموجود جواه
            mainAxisSize: MainAxisSize.min,
            children: [
              // الزر الأول الخاص بعرض حجوزات المريض
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    // الانتقال لصفحة مواعيدي لعرض كل الحجوزات
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyAppointmentsScreen(),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,

                    // بنخلي حواف الزر دائرية
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  // النص اللي بيظهر جوه الزر
                  child: Text(
                    context.tr('View My Appointments'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // الزر التاني الخاص بالرجوع للصفحة الرئيسية
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    // بنرجع لأول صفحة في التطبيق وبنمسح الصفحات اللي اتفتحت قبلها
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },

                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),

                    // بنخلي حواف الزر دائرية
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  // النص اللي بيظهر جوه زر الرجوع
                  child: Text(
                    context.tr('Back to Home'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
