import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/my appointments/appointments_data.dart';
import 'package:grand_hospital_app/modules/screens/my appointments/my_appointments.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';


// الشاشة دي بتظهر بعد نجاح حجز جلسة العلاج الطبيعي
class PhysiotherapyBookingSuccessScreen extends StatefulWidget {
  const PhysiotherapyBookingSuccessScreen({super.key});

  @override
  State<PhysiotherapyBookingSuccessScreen> createState() =>
      _PhysiotherapyBookingSuccessScreenState();
}

// كلاس الحالة اللي بيدير أنيميشن النجاح وحفظ الحجز في Supabase
class _PhysiotherapyBookingSuccessScreenState
    extends State<PhysiotherapyBookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  // متغيرات الأنيميشن
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // متغيرات حالة الحجز
  late String _bookingRef;
  bool _isSaved = false;

  // بيانات الخدمة الثابتة
  static const int _serviceId = 3;
  static const String _serviceName = 'Physiotherapy';
  static const String _serviceSubtitle = 'Recovery, mobility & rehabilitation';
  static const String _servicePrice = 'from 450 EGP · Rehab session';
  static const String _serviceDuration = '30–45 min';
  static const String _serviceLocation =
      'Grand Hospital\nRehab Center · Floor 1';
  static const String _clinicName = 'Grand Hospital · Rehab Center, 1st Floor';
  static const IconData _serviceIcon = Icons.monitor_heart_outlined;

  // هنا بنجهز رقم الحجز وبنشغل الأنيميشن أول ما الصفحة تفتح
  @override
  void initState() {
    super.initState();

    // توليد رقم مرجعي عشوائي للحجز
    _bookingRef = _generateBookingReference();

    // تجهيز وتشغيل أنيميشن علامة النجاح
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.20,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
  }

  // حفظ حجز العلاج الطبيعي في جدول appointments ثم service_details
  Future<void> _saveServiceToSupabase(
    String bookedDate,
    String bookedTime,
  ) async {
    try {
      final supabase = Supabase.instance.client;

      // جلب رقم المريض المسجل من SharedPreferences
      final prefs = await SharedPreferences.getInstance();

      final storedPatientId = prefs.get('patient_id');

      final int? patientId = storedPatientId is int
          ? storedPatientId
          : int.tryParse(storedPatientId?.toString() ?? '');

      // التأكد من وجود رقم المريض
      if (patientId == null) {
        throw Exception('Patient ID not found. Please login again.');
      }

      debugPrint('Patient ID: $patientId');

      // تحويل التاريخ إلى صيغة قاعدة البيانات
      DateTime parsedDate;

      try {
        parsedDate = DateTime.parse(bookedDate);
      } catch (_) {
        parsedDate = DateFormat(
          'EEEE, MMMM d, yyyy',
          'en_US',
        ).parseStrict(bookedDate);
      }

      final formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);

      // تحويل الوقت إلى صيغة قاعدة البيانات
      final parsedTime = DateFormat(
        'h:mm a',
        'en_US',
      ).parseStrict(bookedTime);

      final startDateTime = DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );

      // حساب وقت نهاية جلسة العلاج الطبيعي بعد 45 دقيقة
      final endDateTime = startDateTime.add(
        const Duration(minutes: 45),
      );

      final formattedStartTime = DateFormat(
        'HH:mm:ss',
      ).format(startDateTime);

      final formattedEndTime = DateFormat(
        'HH:mm:ss',
      ).format(endDateTime);

      // إنشاء سجل الموعد في appointments للحصول على appointment_id
      final appointmentRow = await supabase
          .from('appointments')
          .insert({
            'patient_id': patientId,
            'appointment_date': formattedDate,
            'start_time': formattedStartTime,
            'end_time': formattedEndTime,
            'status': 'Confirmed',
          })
          .select('appointment_id')
          .single();

      // حفظ تفاصيل حجز الخدمة في جدول service_details 
      final response = await supabase
          .from('service_details')
          .insert({
            'appointment_id': appointmentRow['appointment_id'],
            'service_id': _serviceId,
            'service_date': formattedDate,
            'service_time': formattedStartTime,
            'status': 'confirmed',
          })
          .select()
          .single();

      debugPrint('Physiotherapy booking saved successfully');
      debugPrint('Booking data: $response');

      // بنبعت إشعار للمستخدم بتأكيد حجز الخدمة
      await notificationService.notifyServiceBooking(
        serviceName: _serviceName,
        subtitle: _serviceSubtitle,
        date: bookedDate,
        time: bookedTime,
        reference: _bookingRef,
        context: mounted ? context : null,
      );

    } catch (e, stackTrace) {
      debugPrint('Supabase service booking error: $e');
      debugPrint('Stack trace: $stackTrace');

      // إظهار رسالة الخطأ للمستخدم
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${context.tr('Booking could not be saved')}: $e',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // بنستقبل بيانات الميعاد ونحفظ الحجز محلياً وفي Supabase
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // حفظ الحجز مرة واحدة فقط عند فتح الشاشة
    if (!_isSaved) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
          {};

      final String bookedDate =
          args['date'] ?? 'Monday, November 2, 2026';

      final String bookedTime = args['time'] ?? '10:30 AM';

      // الحفظ المحلي في التطبيق
      AppointmentsManager.addAppointment(
        AppointmentModel(
          reference: _bookingRef,
          doctorName: _serviceName,
          specialty: _serviceSubtitle,
          clinic: _clinicName,
          icon: _serviceIcon,
          date: bookedDate,
          time: bookedTime,
        ),
      );

      // الحفظ في Supabase
      _saveServiceToSupabase(bookedDate, bookedTime);

      _isSaved = true;
    }
  }

  // بنوقف الـ AnimationController لما الصفحة تتقفل عشان الذاكرة
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // توليد كود حجز عشوائي مكون من 5 أرقام
  String _generateBookingReference() {
    final code = 10000 + Random().nextInt(90000);
    return 'GH-$code';
  }

  // بناء واجهة نجاح الحجز وتفاصيل الميعاد
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};

    final String bookedDate =
        args['date'] ?? 'Monday, November 2, 2026';

    final String bookedTime = args['time'] ?? '10:30 AM';

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              _buildSuccessIcon(),
              const SizedBox(height: 20),
              _buildHeaderTexts(context),
              const SizedBox(height: 24),
              _buildBookingCard(context, bookedDate, bookedTime),
              const SizedBox(height: 20),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomButtons(context),
      ),
    );
  }

  // شريط العنوان العلوي
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        context.tr('Booking Success'),
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
      ),
    );
  }

  // أيقونة النجاح المتحركة
  Widget _buildSuccessIcon() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, size: 40, color: AppColors.primary),
        ),
      ),
    );
  }

  // نصوص التأكيد
  Widget _buildHeaderTexts(BuildContext context) {
    return Column(
      children: [
        Text(
          context.tr("You're booked"),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(
            'Your appointment is confirmed. We look forward to seeing you.',
          ),
          style: TextStyle(fontSize: 14, color: AppColors.greyText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // بطاقة تفاصيل الحجز
  Widget _buildBookingCard(
    BuildContext context,
    String bookedDate,
    String bookedTime,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رقم الحجز المرجعي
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
          Text(
            context.digitsAr(_bookingRef),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: AppColors.border),
          ),

          // معلومات الخدمة
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_serviceIcon, color: AppColors.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(_serviceName),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(_serviceSubtitle),
                      style: TextStyle(fontSize: 13, color: AppColors.greyText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(_servicePrice),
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

          // التاريخ والوقت والموقع
          _buildDetailRow(
            icon: Icons.calendar_today_rounded,
            label: context.tr('Appointment'),
            value: context.trDate(bookedDate),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.access_time_rounded,
            label: context.tr('Time'),
            value:
                '${context.trTime(bookedTime)} · ${context.tr(_serviceDuration)}',
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.location_on_outlined,
            label: context.tr('Location'),
            value: context.tr(_serviceLocation),
          ),
        ],
      ),
    );
  }

  // صف تفصيلي موحد (أيقونة + عنوان + قيمة)
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.searchBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.greyText),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // أزرار التنقل السفلية
  Widget _buildBottomButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                // الجزء ده مسؤول عن الانتقال لصفحة مواعيدي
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                context.tr('View My Appointments'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {
                // الرجوع للشاشة الرئيسية
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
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
    );
  }
}
