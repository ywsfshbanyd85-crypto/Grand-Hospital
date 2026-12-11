import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/screens/Select%20Appointment/select_appointment_screen.dart';

// الكلاس ده مسؤول عن عرض صفحة تفاصيل أي دكتور (بياخد بيانات الدكتور واسم التخصص)
class DoctorDetailsScreen extends StatelessWidget {
  // بيانات الدكتور اللي جاية من Supabase
  final DoctorModel doctor;
  // اسم التخصص الطبي للدكتور
  final String specialtyName;

  const DoctorDetailsScreen({
    super.key,
    required this.doctor,
    required this.specialtyName,
  });

  // الدالة دي بتبني واجهة صفحة تفاصيل الدكتور بالكامل
  @override
  Widget build(BuildContext context) {
    // Scaffold هو الهيكل الأساسي للشاشة
    return Scaffold(
      backgroundColor: AppColors.background,
      // SafeArea بتبعد المحتوى عن النوتش وشريط الحالة بتاع الموبايل
      body: SafeArea(
        // Column بترتب الهيدر والمحتوى القابل للتمرير وزرار الحجز تحت بعض
        child: Column(
          children: [
            _buildHeader(context),
            // Expanded بتخلي المحتوى ياخد باقي المساحة الفاضية في الشاشة
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildProfileSection(context),
                    const SizedBox(height: 16),
                    _buildStatsSection(),
                    const SizedBox(height: 16),
                    _buildAboutSection(context),
                    const SizedBox(height: 18),
                    _buildInfoCardSection(context),
                  ],
                ),
              ),
            ),
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني الشريط العلوي اللي فيه سهم الرجوع وعنوان الصفحة
  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            GestureDetector(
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
            Text(
              context.tr('Doctor Details'),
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

  // القسم ده بيعرض صورة الدكتور واسمه وتخصصه وشارة إنه متاح لاستقبال مرضى جدد
  Widget _buildProfileSection(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 112,
            height: 112,
            child: Image.asset(doctor.imagePath, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr(doctor.fullName),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr(specialtyName),
          style: TextStyle(
            fontSize: 15,
            height: 22 / 15,
            color: AppColors.greyText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 160,
          height: 21,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.greenBackground,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            context.tr('Accepting new patients'),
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

  // القسم ده بيعرض 3 كروت جنب بعض لإحصائيات الدكتور: الخبرة، التقييم، وعدد المرضى
  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(value: doctor.experience, label: 'Experience'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(value: doctor.rating, label: 'Patient rating'),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              value: doctor.patientsTreated,
              label: 'Patients treated',
            ),
          ),
        ],
      ),
    );
  }

  // القسم ده بيعرض نبذة مختصرة عن الدكتور وأسلوبه في العلاج علشان المريض يطمن قبل الحجز
  Widget _buildAboutSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(doctor.aboutTitle),
              style: TextStyle(
                fontSize: 18,
                height: 24 / 18,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              context.tr(doctor.aboutBody),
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

  // الكارت ده بيجمع المؤهلات العلمية ومكان العيادة وسعر الكشف في مكان واحد واضح
  Widget _buildInfoCardSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.searchBackground, width: 1.5),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.school_outlined,
            label: 'Qualifications',
            value: doctor.qualification,
          ),
          const SizedBox(height: 14),
          const _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Clinic',
            value: 'Grand Hospital · Outpatient Clinic',
          ),
          const SizedBox(height: 11),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(
                width: 160,
                child: Text(
                  context.tr('Consultation fee'),
                  style: TextStyle(fontSize: 14, color: AppColors.greyText),
                ),
              ),
              Text(
                context.tr('${doctor.consultationFee.toInt()} EGP'),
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

  // الشريط السفلي الثابت اللي فيه زرار حجز الموعد، ولما المستخدم يضغط عليه بننقله لصفحة اختيار الموعد الموحدة
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.searchBackground)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          // لما المستخدم يضغط على زرار الحجز بننقله لصفحة اختيار الموعد الموحدة
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SelectAppointmentScreen(
                  doctor: doctor,
                  specialtyName: specialtyName,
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
            context.tr('Book Appointment'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// كلاس بيعرض كارت إحصائية واحدة للدكتور (الخبرة أو التقييم أو عدد المرضى)
class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: AppColors.searchBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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

// كلاس بيعرض صف معلومة واحدة بأيقونة وعنوان وقيمة (زي المؤهلات أو مكان العيادة)
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(label),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 14 / 11.5,
                  color: AppColors.greyText,
                ),
              ),
              const SizedBox(height: 3),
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
