import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/booking_service/physiotherapy.dart';

// الشاشة دي مسؤولة عن اختيار ميعاد وتاريخ حجز جلسات العلاج الطبيعي
class BookPhysiotherapyScreen extends StatefulWidget {
  const BookPhysiotherapyScreen({super.key});

  @override
  State<BookPhysiotherapyScreen> createState() =>
      _BookPhysiotherapyScreenState();
}

// كلاس الحالة اللي بيدير اختيار التاريخ والوقت في صفحة حجز العلاج الطبيعي
class _BookPhysiotherapyScreenState extends State<BookPhysiotherapyScreen> {
  // قائمة الأيام المتاحة للحجز (٧ أيام متتالية)
  final List<DateTime> _dates = List.generate(
    7,
    (i) => DateTime(2026, 11, 2).add(Duration(days: i)),
  );

  // أسماء الأيام والشهور ومؤشر اليوم والوقت المختارين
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

  int _selectedDateIndex = 0;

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

  int _selectedTimeIndex = 3;

  DateTime get _selectedDate => _dates[_selectedDateIndex];

  // بناء واجهة اختيار الميعاد وتحديد ألوان الصفحة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServiceCard(),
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

  // الكارت اللي بيعرض تفاصيل خدمة العلاج الطبيعي وسعرها
  Widget _buildServiceCard() {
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
                'images/physiotherapy.jpg',
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.monitor_heart_outlined,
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
                  context.tr('Physiotherapy'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Recovery, mobility & rehabilitation'),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('from 450 EGP · Rehab session'),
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

  // قسم اختيار اليوم من القائمة الأفقية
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
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final date = _dates[index];
              final isSelected = index == _selectedDateIndex;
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

  // قسم اختيار الوقت المتاح من الشبكة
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

  // ملخص الزيارة اللي المستخدم اختارها (التاريخ والوقت والمكان)
  Widget _buildSelectedVisit() {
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
            context.tr('30–45 min session · Rehab Center, 1st Floor'),
            style: TextStyle(fontSize: 13, color: AppColors.greyText),
          ),
        ],
      ),
    );
  }

  // الشريط السفلي اللي فيه زرار المتابعة لتأكيد الحجز
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(color: AppColors.background),
      child: SizedBox(
        height: 54,
        child: ElevatedButton(
          onPressed: () {
            final dayName = _fullWeekDays[_selectedDate.weekday - 1];
            final monthName = _months[_selectedDate.month - 1];
            final formattedDate =
                '$dayName, $monthName ${_selectedDate.day}, ${_selectedDate.year}';
            final formattedTime = _times[_selectedTimeIndex];
            // الجزء ده مسؤول عن تجهيز البيانات والانتقال لصفحة تأكيد الحجز
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const PhysiotherapyBookingSuccessScreen(),
                settings: RouteSettings(
                  arguments: {
                    'service': 'Physiotherapy',
                    'date': formattedDate,
                    'time': formattedTime,
                  },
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
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
