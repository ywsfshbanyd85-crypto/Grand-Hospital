import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/booking_success/booking_success_screen.dart';

// الكلاس ده مسؤول عن صفحة الحجز الموحدة للتطبيق كله، وبتتغير أوتوماتيك حسب الدكتور أو الخدمة المختارة
class SelectAppointmentScreen extends StatefulWidget {
  // بيانات الدكتور لو المستخدم بيحجز كشف مع دكتور
  final DoctorModel? doctor;
  // اسم التخصص الطبي لو الحجز لدكتور
  final String? specialtyName;
  // بيانات الخدمة لو المستخدم بيحجز خدمة طبية
  final ServiceModel? service;

  // Constructor بيستقبل بيانات الدكتور أو الخدمة، و assert بتضمن إن واحد منهم موجود وقت التشغيل
  const SelectAppointmentScreen({
    super.key,
    this.doctor,
    this.specialtyName,
    this.service,
  }) : assert(
         doctor != null || service != null,
         'Must provide either doctor or service',
       );

  // ربط الصفحة بكلاس الحالة اللي بيدير اختيار اليوم والساعة
  @override
  State<SelectAppointmentScreen> createState() =>
      _SelectAppointmentScreenState();
}

// الكلاس ده بيدير حالة صفحة اختيار الموعد (اليوم المختار والساعة المختارة)
class _SelectAppointmentScreenState extends State<SelectAppointmentScreen> {
  // قائمة الأيام المتاحة للحجز (7 أيام متتالية تبدأ من تاريخ اليوم)
  late final List<DateTime> _dates = List.generate(7, (i) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).add(Duration(days: i));
  });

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

  // رقم اليوم المختار في القائمة (0 يعني أول يوم وهو النهارده)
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

  // رقم الميعاد المختار في البداية (3 يعني الساعة 10:30 AM)
  int _selectedTimeIndex = 3;

  // بترجع كائن DateTime بتاع اليوم المختار حالياً
  DateTime get _selectedDate => _dates[_selectedDateIndex];
  // بتحدد هل الحجز ده لخدمة طبية ولا لدكتور
  bool get _isService => widget.service != null;

  // الدالة دي بتبني واجهة اختيار الموعد بالكامل
  @override
  Widget build(BuildContext context) {
    // Scaffold هو الهيكل الأساسي للشاشة
    return Scaffold(
      backgroundColor: AppColors.background,
      // AppBar ده الشريط العلوي اللي فيه زرار الرجوع وعنوان الصفحة
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(
            context.backChevronIcon,
            color: AppColors.darkText,
            size: 28,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          context.tr('Select Appointment'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
      ),
      // SingleChildScrollView بيخلي الصفحة تتحرك لو الشاشة صغيرة
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        // Column بترتب كارت الهدف واختيار اليوم والوقت وملخص الزيارة تحت بعض
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // كارت الملخص العلوي بيتغير أوتوماتيك حسب الدكتور أو الخدمة
            _buildTargetCard(),
            const SizedBox(height: 24),
            _buildDateSection(),
            const SizedBox(height: 24),
            _buildTimeSection(),
            const SizedBox(height: 24),
            _buildSelectedVisit(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // الكارت العلوي بيتغير تلقائياً: لو بنحجز خدمة بيعرض بيانات الخدمة، ولو بنحجز دكتور بيعرض بيانات الدكتور
  Widget _buildTargetCard() {
    // بنحدد الصورة والعنوان والوصف والسعر حسب نوع الحجز (_isService)
    final String imagePath =
        _isService ? widget.service!.imagePath : widget.doctor!.imagePath;
    final String title =
        _isService ? widget.service!.serviceName : widget.doctor!.fullName;
    final String subtitle = _isService
        ? widget.service!.shortSubtitle
        : (widget.specialtyName ?? '');
    final String priceLine = _isService
        ? widget.service!.priceWithTypeLabel
        : '${widget.doctor!.consultationFee.toInt()} EGP · In-person consultation';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 56,
              height: 56,
              color: AppColors.cardBackground,
              child: Image.asset(
                imagePath,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  _isService ? widget.service!.icon : Icons.person_outline,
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
                  context.tr(title),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(subtitle),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(priceLine),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // القسم ده بيعرض اسم الشهر والسنة وقائمة الأيام الأفقية علشان المريض يختار اليوم المناسب
  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Choose a date'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(context.backChevronIcon, color: AppColors.primary, size: 20),
            Text(
              context.trMonthYear(_selectedDate),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            Icon(
              context.forwardChevronIcon,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
        const SizedBox(height: 14),
        // ListView.separated بتعرض الأيام بالعرض مع مسافة ثابتة بين كل يوم والتاني
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final date = _dates[index];
              final isSelected = index == _selectedDateIndex;
              // لما المريض يضغط على أي يوم، بنحدث _selectedDateIndex بـ setState علشان يتلون بالأزرق وتتحدث المواعيد
              return GestureDetector(
                onTap: () => setState(() => _selectedDateIndex = index),
                child: Container(
                  width: 62,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.tr(_weekDays[date.weekday - 1]),
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? Colors.white : AppColors.greyText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.digitsAr(date.day.toString().padLeft(2, '0')),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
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

  // القسم ده بيعرض شبكة المواعيد المتاحة لليوم المختار علشان المريض يختار الساعة المناسبة
  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Available times'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.trSelectedDayHeader(_selectedDate),
          style: TextStyle(fontSize: 13, color: AppColors.greyText),
        ),
        const SizedBox(height: 14),
        // GridView.builder بترتب المواعيد المتاحة في شبكة من 3 أعمدة
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _times.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 48,
          ),
          itemBuilder: (context, index) {
            final isSelected = index == _selectedTimeIndex;
            return GestureDetector(
              onTap: () => setState(() => _selectedTimeIndex = index),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  context.trTime(_times[index]),
                  style: TextStyle(
                    fontSize: 15,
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

  // الكارت ده بيعرض ملخص الحجز اللي المريض اختاره لحد دلوقتي (التاريخ والوقت والمدة والمكان)
  Widget _buildSelectedVisit() {
    final String visitFooter = _isService
        ? widget.service!.visitNote
        : '30-minute consultation · Outpatient Clinic';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Your selected visit'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 12),
          Text(
            context.tr(visitFooter),
            style: TextStyle(fontSize: 13, color: AppColors.greyText),
          ),
        ],
      ),
    );
  }

  // الشريط السفلي الثابت اللي فيه زرار Continue علشان ننتقل لصفحة تأكيد الحجز ونحفظ البيانات
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(color: AppColors.surface),
      child: SizedBox(
        height: 54,
        child: ElevatedButton(
          // لما المستخدم يضغط على Continue بنجهز التاريخ والوقت وننقله لصفحة تأكيد الحجز الموحدة
          onPressed: () {
            final dayName = _fullWeekDays[_selectedDate.weekday - 1];
            final monthName = _months[_selectedDate.month - 1];
            final formattedDate =
                '$dayName, $monthName ${_selectedDate.day}, ${_selectedDate.year}';
            final formattedTime = _times[_selectedTimeIndex];

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BookingSuccessScreen(
                  doctor: widget.doctor,
                  specialtyName: widget.specialtyName,
                  service: widget.service,
                  selectedDate: _selectedDate,
                  bookedDate: formattedDate,
                  bookedTime: formattedTime,
                ),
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
            context.tr('Continue'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
