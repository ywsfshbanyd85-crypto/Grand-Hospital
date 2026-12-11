import 'dart:math';
import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/screens/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/appointments_data.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';

// الكلاس ده مسؤول عن صفحة تأكيد الحجز الموحدة (سواء حجز دكتور أو خدمة طبية)
class BookingSuccessScreen extends StatefulWidget {
  // بيانات الدكتور والخدمة والتاريخ والوقت اللي جايين من صفحة اختيار الموعد
  final DoctorModel? doctor;
  final String? specialtyName;
  final ServiceModel? service;
  final DateTime selectedDate;
  final String bookedDate;
  final String bookedTime;

  // Constructor بيستقبل بيانات الحجز، و assert بتتأكد إننا باعتين دكتور أو خدمة على الأقل
  const BookingSuccessScreen({
    super.key,
    this.doctor,
    this.specialtyName,
    this.service,
    required this.selectedDate,
    required this.bookedDate,
    required this.bookedTime,
  }) : assert(
         doctor != null || service != null,
         'Must provide either doctor or service',
       );

  // ربط الشاشة بكلاس الحالة اللي بيدير الأنيميشن وحفظ الحجز في Supabase
  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

// الكلاس ده بيدير الأنيميشن بتاع علامة الصح وحفظ الحجز محلياً وفي Supabase
class _BookingSuccessScreenState extends State<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  // متغيرات التحكم في حركة التكبير والظهور التدريجي لعلامة الصح
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // رقم الحجز المميز اللي بيتولد عشوائياً (زي GH-12345)
  late String _bookingRef;
  // متغير بيضمن إن الحجز يتحفظ مرة واحدة فقط وميتكررش مع إعادة البناء
  bool _isSaved = false;

  // بتحدد هل الحجز الحالي لخدمة طبية ولا لدكتور
  bool get _isService => widget.service != null;

  // الدالة دي بتجهز رقم الحجز والأنيميشن أول ما الشاشة تفتح
  @override
  void initState() {
    super.initState();
    _bookingRef = _generateBookingReference();

    // بنجهز AnimationController علشان يدير حركة التكبير والظهور التدريجي لمدة 1.5 ثانية
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.20).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
  }

  // الدالة دي بتشتغل بعد تجهيز السياق وبنحفظ فيها الحجز في الذاكرة المحلية وSupabase
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // لو الحجز لسه متحفظش، بنحفظه محلياً وفي Supabase مرة واحدة بس عشان ما يتكررش
    if (!_isSaved) {
      _isSaved = true;

      // 1. الحفظ المحلي في التطبيق علشان يظهر في صفحة My Appointments
      AppointmentsManager.addAppointment(
        AppointmentModel(
          reference: _bookingRef,
          doctorName: _isService
              ? widget.service!.serviceName
              : widget.doctor!.fullName,
          specialty: _isService
              ? widget.service!.shortSubtitle
              : (widget.specialtyName ?? ''),
          clinic: _isService
              ? widget.service!.location
              : 'Grand Hospital · Outpatient Clinic',
          imagePath: _isService
              ? widget.service!.imagePath
              : widget.doctor!.imagePath,
          date: widget.bookedDate,
          time: widget.bookedTime,
        ),
      );

      // 2. الحفظ في Supabase
      _saveBookingToSupabase();
    }
  }

  // الدالة دي بتتصل بـ Supabase وتحفظ الحجز في جدول appointments (وكمان service_details لو خدمة)
  Future<void> _saveBookingToSupabase() async {
    try {
      // بنجهز عميل Supabase وبنقرأ رقم المريض المحفوظ في ذاكرة الموبايل
      final supabase = Supabase.instance.client;
      final prefs = await SharedPreferences.getInstance();
      final storedId = prefs.get('patient_id');
      int? patientId = storedId is int
          ? storedId
          : int.tryParse(storedId?.toString() ?? '');

      // لو رقم المريض مش موجود محلياً، بنجيب آخر مريض مسجل من جدول patients كحل احتياطي
      if (patientId == null) {
        final latestPatient = await supabase
            .from('patients')
            .select('patient_id')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        patientId = (latestPatient?['patient_id'] as num?)?.toInt();
      }

      if (patientId == null) {
        throw Exception('Patient ID not found. Please login again.');
      }

      final d = widget.selectedDate;
      final formattedDate =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      final duration = _isService ? widget.service!.durationMinutes : 30;
      final times = HospitalCatalog.formatTimeRange(
        widget.bookedTime,
        durationMinutes: duration,
      );

      if (_isService) {
        // إنشاء سجل الموعد في appointments للحصول على appointment_id
        final appointmentRow = await supabase
            .from('appointments')
            .insert({
              'patient_id': patientId,
              'appointment_date': formattedDate,
              'start_time': times.startTime,
              'end_time': times.endTime,
              'status': 'Confirmed',
            })
            .select('appointment_id')
            .single();

        // حفظ تفاصيل حجز الخدمة في الجدول الوسيط service_details   
        await supabase.from('service_details').insert({
          'appointment_id': appointmentRow['appointment_id'],
          'service_id': widget.service!.serviceId,
          'service_date': formattedDate,
          'service_time': times.startTime,
          'status': 'Confirmed',
        });

        await notificationService.notifyServiceBooking(
          serviceName: widget.service!.serviceName,
          subtitle: widget.service!.shortSubtitle,
          date: widget.bookedDate,
          time: widget.bookedTime,
          reference: _bookingRef,
          context: mounted ? context : null,
        );
      } else {
        // حفظ حجز الدكتور في جدول appointments
        await supabase.from('appointments').insert({
          'patient_id': patientId,
          'doctor_id': widget.doctor!.doctorId,
          'appointment_date': formattedDate,
          'start_time': times.startTime,
          'end_time': times.endTime,
          'status': 'Confirmed',
        });

        await notificationService.notifyDoctorBooking(
          doctorName: widget.doctor!.fullName,
          specialty: widget.specialtyName ?? '',
          date: widget.bookedDate,
          time: widget.bookedTime,
          reference: _bookingRef,
          context: mounted ? context : null,
        );
      }
      // لو الحجز فشل لأي سبب (زي مشكلة نت)، بنطبع الخطأ ونعرض رسالة تنبيه حمراء للمستخدم
    } catch (e) {
      debugPrint('Supabase booking error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.tr('Booking could not be saved')}: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // تنظيف AnimationController من الذاكرة لما الصفحة تتقفل
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // الدالة دي بتولد رقم حجز عشوائي مكون من 5 أرقام بصيغة GH-XXXXX
  String _generateBookingReference() {
    final random = Random();
    final code = 10000 + random.nextInt(90000);
    return 'GH-$code';
  }

  // الدالة دي بتبني واجهة تأكيد الحجز وتعرض الكارت والأزرار
  @override
  Widget build(BuildContext context) {
    final String primaryName = _isService
        ? widget.service!.serviceName
        : widget.doctor!.fullName;
    final String secondaryText = _isService
        ? widget.service!.shortSubtitle
        : (widget.specialtyName ?? '');
    final String priceLine = _isService
        ? widget.service!.priceLabel
        : '${widget.doctor!.consultationFee.toInt()} EGP consultation';
    final String durationLine = _isService
        ? widget.service!.durationLabel
        : '30 minutes';
    final String locationLine = _isService
        ? widget.service!.location
        : 'Grand Hospital\nOutpatient Clinic · Floor 2';

    // PopScope بتمنع المستخدم يرجع بزر الرجوع بتاع الموبايل لصفحة اختيار الميعاد تاني
    return PopScope(
      canPop: false,
      // Scaffold هو الهيكل الأساسي للشاشة
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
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
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              ScaleTransition(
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
                    child: Icon(
                      Icons.check,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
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
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 50,
                            height: 50,
                            color: AppColors.cardBackground,
                            child: Image.asset(
                              _isService
                                  ? widget.service!.imagePath
                                  : widget.doctor!.imagePath,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                _isService
                                    ? widget.service!.icon
                                    : Icons.person_outline,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr(primaryName),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr(secondaryText),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.greyText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr(priceLine),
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Appointment'),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.trDate(widget.bookedDate),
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.access_time_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Time'),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${context.trTime(widget.bookedTime)} · ${context.tr(durationLine)}',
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('Location'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.greyText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr(locationLine),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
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
              // الشريط السفلي الثابت فيه زرارين: عرض مواعيدي أو الرجوع للصفحة الرئيسية
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                   Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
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
        ),
      ),
    );
  }
}
