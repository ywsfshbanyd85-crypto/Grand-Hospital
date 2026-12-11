import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// الكلاس ده بيمثل بيانات التخصص الطبي اللي بتيجي من جدول medical_specialties ومعاه أيقونته في الواجهة
class SpecialtyModel {
  final int specialtyId;
  final String specialtyName;
  final String description;
  final IconData icon;
  final String doctorsCountLabel;

  const SpecialtyModel({
    required this.specialtyId,
    required this.specialtyName,
    required this.description,
    required this.icon,
    this.doctorsCountLabel = '3 doctors',
  });

  // الدالة دي بتحول الصف اللي راجع من Supabase لكائن SpecialtyModel جاهز للعرض
  factory SpecialtyModel.fromMap(Map<String, dynamic> map) {
    final id = (map['specialty_id'] as num).toInt();
    return SpecialtyModel(
      specialtyId: id,
      specialtyName: map['specialty_name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      icon: _iconForSpecialty(id),
    );
  }

  // الدالة دي بتربط كل تخصص برقم id بتاعه بالأيقونة المناسبة في التطبيق
  static IconData _iconForSpecialty(int id) {
    switch (id) {
      case 1:
        return Icons.medical_services_outlined;
      case 2:
        return Icons.psychology_outlined;
      case 3:
        return Icons.monitor_heart_outlined;
      case 4:
        return Icons.child_care;
      case 5:
        return Icons.healing_outlined;
      case 6:
        return Icons.face_outlined;
      default:
        return Icons.local_hospital_outlined;
    }
  }
}

// الكلاس ده بيمثل بيانات الدكتور اللي بتيجي من جدول doctors في Supabase
class DoctorModel {
  final int doctorId;
  final String fullName;
  final String qualification;
  final int specialtyId;
  final double consultationFee;
  final String imagePath;
  final String experience;
  final String rating;
  final String patientsTreated;
  final String nextAvailable;
  final String aboutTitle;
  final String aboutBody;

  const DoctorModel({
    required this.doctorId,
    required this.fullName,
    required this.qualification,
    required this.specialtyId,
    required this.consultationFee,
    required this.imagePath,
    required this.experience,
    required this.rating,
    required this.patientsTreated,
    required this.nextAvailable,
    required this.aboutTitle,
    required this.aboutBody,
  });

  // الدالة دي بتحول بيانات الدكتور من Supabase لكائن DoctorModel وبتكمل معاه الصورة والنبذة
  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    final id = (map['doctor_id'] as num).toInt();
    final meta = _doctorUiMeta[id] ?? _defaultDoctorMeta(map['full_name']?.toString() ?? '');
    return DoctorModel(
      doctorId: id,
      fullName: map['full_name']?.toString() ?? '',
      qualification: map['qualification']?.toString() ?? '',
      specialtyId: (map['specialty_id'] as num?)?.toInt() ?? 1,
      consultationFee: double.tryParse(map['consultation_fee']?.toString() ?? '400') ?? 400,
      imagePath: meta.imagePath,
      experience: meta.experience,
      rating: meta.rating,
      patientsTreated: meta.patientsTreated,
      nextAvailable: meta.nextAvailable,
      aboutTitle: meta.aboutTitle,
      aboutBody: meta.aboutBody,
    );
  }

  // لو الدكتور جديد ومالوش بيانات واجهة مسجلة بنجهز له بيانات عرض افتراضية
  static _DoctorUiMeta _defaultDoctorMeta(String fullName) {
    final shortName = fullName.replaceFirst('Dr. ', '').split(' ').first;
    return _DoctorUiMeta(
      imagePath: 'images/01_Ahmed_Gabr.png',
      experience: '10 years',
      rating: '4.8 / 5',
      patientsTreated: '1,200+',
      nextAvailable: 'Today, 10:30 AM',
      aboutTitle: 'About Dr. $shortName',
      aboutBody:
          'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
    );
  }
}

// كلاس داخلي بيجمع بيانات العرض الخاصة بالدكتور (الصورة والخبرة والتقييم والنبذة)
class _DoctorUiMeta {
  final String imagePath;
  final String experience;
  final String rating;
  final String patientsTreated;
  final String nextAvailable;
  final String aboutTitle;
  final String aboutBody;

  const _DoctorUiMeta({
    required this.imagePath,
    required this.experience,
    required this.rating,
    required this.patientsTreated,
    required this.nextAvailable,
    required this.aboutTitle,
    required this.aboutBody,
  });
}

// خريطة بتربط رقم كل دكتور بصورته وإحصائياته ونبذته المعروضة في الشاشة
const Map<int, _DoctorUiMeta> _doctorUiMeta = {
  1: _DoctorUiMeta(
    imagePath: 'images/01_Ahmed_Gabr.png',
    experience: '12 years',
    rating: '4.9 / 5',
    patientsTreated: '1,400+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Ahmed',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  2: _DoctorUiMeta(
    imagePath: 'images/02_Dina_Abdel_Fattah.png',
    experience: '9 years',
    rating: '4 / 5',
    patientsTreated: '1,100+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Dina',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  3: _DoctorUiMeta(
    imagePath: 'images/03_Ibrahim_Magdy.png',
    experience: '15 years',
    rating: '5 / 5',
    patientsTreated: '1,600+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Ibrahim',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  4: _DoctorUiMeta(
    imagePath: 'images/04_Shadi_Kamal.png',
    experience: '12 years',
    rating: '4.7 / 5',
    patientsTreated: '1,500+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Shadi',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  5: _DoctorUiMeta(
    imagePath: 'images/05_Andro_Armia.png',
    experience: '9 years',
    rating: '4.5 / 5',
    patientsTreated: '1,600+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Andro',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  6: _DoctorUiMeta(
    imagePath: 'images/06_Wael_Mamdouh.png',
    experience: '15 years',
    rating: '5 / 5',
    patientsTreated: '1,800+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Wael',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  7: _DoctorUiMeta(
    imagePath: 'images/07_Rami_Raafat.png',
    experience: '12 years',
    rating: '4 / 5',
    patientsTreated: '1,600+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Rami',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  8: _DoctorUiMeta(
    imagePath: 'images/08_Yahya_Zakaria.png',
    experience: '9 years',
    rating: '4.5 / 5',
    patientsTreated: '1,900+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Yahya',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  9: _DoctorUiMeta(
    imagePath: 'images/09_Amira_El_Mohammadi.png',
    experience: '15 years',
    rating: '5 / 5',
    patientsTreated: '1,900+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Amira',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  10: _DoctorUiMeta(
    imagePath: 'images/10_Ahmed_Hassan.png',
    experience: '12 years',
    rating: '4 / 5',
    patientsTreated: '1,400+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Ahmed',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  11: _DoctorUiMeta(
    imagePath: 'images/11_Mariam_Adel.png',
    experience: '9 years',
    rating: '4.1 / 5',
    patientsTreated: '1,500+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Mariam',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  12: _DoctorUiMeta(
    imagePath: 'images/12_Omar_Khaled.png',
    experience: '15 years',
    rating: '5 / 5',
    patientsTreated: '1,900+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Omar',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  13: _DoctorUiMeta(
    imagePath: 'images/13_Mohamed_Samir.png',
    experience: '12 years',
    rating: '4.9 / 5',
    patientsTreated: '1,500+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Mohamed',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  14: _DoctorUiMeta(
    imagePath: 'images/14_Karim_Ashraf.png',
    experience: '9 years',
    rating: '4.1 / 5',
    patientsTreated: '1,400+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Karim',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  15: _DoctorUiMeta(
    imagePath: 'images/15_Youssef_Tarek.png',
    experience: '15 years',
    rating: '5 / 5',
    patientsTreated: '1,900+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Youssef',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  16: _DoctorUiMeta(
    imagePath: 'images/16_Jessy_Sharm.png',
    experience: '12 years',
    rating: '4.8 / 5',
    patientsTreated: '1,600+',
    nextAvailable: 'Today, 10:30 AM',
    aboutTitle: 'About Dr. Jessy',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  17: _DoctorUiMeta(
    imagePath: 'images/17_Victor_Michael.png',
    experience: '9 years',
    rating: '4.1 / 5',
    patientsTreated: '1,400+',
    nextAvailable: 'Today, 2:00 PM',
    aboutTitle: 'About Dr. Victor',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
  18: _DoctorUiMeta(
    imagePath: 'images/18_Walter_Jonathan.png',
    experience: '15 years',
    rating: '4.9 / 5',
    patientsTreated: '1,700+',
    nextAvailable: 'Tomorrow, 9:00 AM',
    aboutTitle: 'About Dr. Walter',
    aboutBody:
        'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.',
  ),
};

// الكلاس ده بيمثل بيانات الخدمة الطبية اللي بتيجي من جدول services في Supabase
class ServiceModel {
  final int serviceId;
  final String serviceName;
  final String description;
  final double price;
  final int durationMinutes;
  final String imagePath;
  final IconData icon;
  final String shortSubtitle;
  final String durationLabel;
  final String priceLabel;
  final String priceWithTypeLabel;
  final String preparation;
  final String location;
  final String reportNote;
  final String visitNote;

  const ServiceModel({
    required this.serviceId,
    required this.serviceName,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.imagePath,
    required this.icon,
    required this.shortSubtitle,
    required this.durationLabel,
    required this.priceLabel,
    required this.priceWithTypeLabel,
    required this.preparation,
    required this.location,
    required this.reportNote,
    required this.visitNote,
  });

  // الدالة دي بتحول بيانات الخدمة من Supabase لكائن ServiceModel مع تفاصيل العرض والتحضير
  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    final id = (map['service_id'] as num).toInt();
    final price = double.tryParse(map['price']?.toString() ?? '0') ?? 0;
    final duration = (map['duration'] as num?)?.toInt() ?? 30;
    final meta = _serviceUiMeta[id] ??
        _ServiceUiMeta(
          imagePath: 'images/health_checkups.png',
          icon: Icons.medical_services_outlined,
          shortSubtitle: map['description']?.toString() ?? '',
          durationLabel: '$duration min',
          priceLabel: 'from ${price.toInt()} EGP',
          priceWithTypeLabel: 'from ${price.toInt()} EGP · Service',
          preparation: '• Bring your ID and any previous medical records.',
          location: 'Grand Hospital · Main Building',
          reportNote: 'Your report will be ready soon after your visit.',
          visitNote: '$duration min session · Grand Hospital',
        );

    return ServiceModel(
      serviceId: id,
      serviceName: map['service_name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: price,
      durationMinutes: duration,
      imagePath: meta.imagePath,
      icon: meta.icon,
      shortSubtitle: meta.shortSubtitle,
      durationLabel: meta.durationLabel,
      priceLabel: meta.priceLabel,
      priceWithTypeLabel: meta.priceWithTypeLabel,
      preparation: meta.preparation,
      location: meta.location,
      reportNote: meta.reportNote,
      visitNote: meta.visitNote,
    );
  }
}

// كلاس داخلي بيجمع تفاصيل الواجهة الإضافية لكل خدمة (الصورة والمكان وتعليمات التحضير)
class _ServiceUiMeta {
  final String imagePath;
  final IconData icon;
  final String shortSubtitle;
  final String durationLabel;
  final String priceLabel;
  final String priceWithTypeLabel;
  final String preparation;
  final String location;
  final String reportNote;
  final String visitNote;

  const _ServiceUiMeta({
    required this.imagePath,
    required this.icon,
    required this.shortSubtitle,
    required this.durationLabel,
    required this.priceLabel,
    required this.priceWithTypeLabel,
    required this.preparation,
    required this.location,
    required this.reportNote,
    required this.visitNote,
  });
}

// خريطة بتربط رقم كل خدمة بالصورة وتعليمات التحضير والمكان الخاص بيها
const Map<int, _ServiceUiMeta> _serviceUiMeta = {
  1: _ServiceUiMeta(
    imagePath: 'images/health_checkups.png',
    icon: Icons.assignment_outlined,
    shortSubtitle: 'Preventive screening packages',
    durationLabel: '45–60 min',
    priceLabel: 'from 800 EGP',
    priceWithTypeLabel: 'from 800 EGP · Full checkup',
    preparation:
        '• Fast overnight (8–10 hours) with plain water allowed.\n'
        '• Get enough rest the night before your screening.\n'
        '• Bring previous medical records and current medications.\n'
        '• Wear comfortable clothing for routine checks.',
    location: 'Grand Hospital · Checkup Unit, 2nd Floor',
    reportNote: 'Your report is usually ready within 24 hours.',
    visitNote: '45–60 min checkup · Checkup Unit, 2nd Floor',
  ),
  2: _ServiceUiMeta(
    imagePath: 'images/laboratory Tests.png',
    icon: Icons.science_outlined,
    shortSubtitle: 'Blood tests & health diagnostics',
    durationLabel: '10–15 min',
    priceLabel: 'from 150 EGP',
    priceWithTypeLabel: 'from 150 EGP · Sample collection',
    preparation:
        '• Fast for 8–12 hours if requested for blood sugar or lipids.\n'
        '• Drink plain water to stay hydrated.\n'
        '• Avoid heavy exercise before sample collection.\n'
        '• Bring your ID and test request form.',
    location: 'Grand Hospital · Main Lab, 1st Floor',
    reportNote: 'Your report is usually ready within 24 hours.',
    visitNote: '10–15 min sample collection · Main Lab, 1st Floor',
  ),
  3: _ServiceUiMeta(
    imagePath: 'images/physiotherapy.png',
    icon: Icons.accessibility_new,
    shortSubtitle: 'Recovery, mobility & rehabilitation',
    durationLabel: '30–45 min',
    priceLabel: 'from 450 EGP',
    priceWithTypeLabel: 'from 450 EGP · Rehab session',
    preparation:
        '• Wear loose, comfortable clothes and supportive shoes.\n'
        '• Bring any X-ray, MRI, or orthopedic notes.\n'
        '• Arrive 10 minutes early for assessment.\n'
        '• Let your therapist know about any new pain.',
    location: 'Grand Hospital · Rehab Center, 1st Floor',
    reportNote: 'Progress notes are updated after each session.',
    visitNote: '30–45 min session · Rehab Center, 1st Floor',
  ),
  4: _ServiceUiMeta(
    imagePath: 'images/radiology & rmaging.png',
    icon: Icons.center_focus_weak,
    shortSubtitle: 'X-ray, ultrasound, CT & MRI',
    durationLabel: '15–40 min',
    priceLabel: 'from 400 EGP',
    priceWithTypeLabel: 'from 400 EGP · Diagnostic scan',
    preparation:
        '• Wear comfortable clothing and remove metal accessories.\n'
        '• Follow fasting instructions if required for your scan.\n'
        '• Tell the team if you may be pregnant or have implants.\n'
        '• Bring previous imaging reports and doctor referral.',
    location: 'Grand Hospital · Radiology, Ground Floor',
    reportNote: 'Your report is usually ready within 24 hours.',
    visitNote: '15–40 min scan · Radiology, Ground Floor',
  ),
  5: _ServiceUiMeta(
    imagePath: 'images/vaccination.png',
    icon: Icons.vaccines_outlined,
    shortSubtitle: 'Routine & seasonal protection',
    durationLabel: '15 min',
    priceLabel: 'from 200 EGP',
    priceWithTypeLabel: 'from 200 EGP · Immunization',
    preparation:
        '• Bring your vaccination record or ID.\n'
        '• Inform staff of any allergies or past reactions.\n'
        '• Eat normally and stay hydrated before your visit.\n'
        '• Plan to stay for a brief observation after the shot.',
    location: 'Grand Hospital · Immunization Clinic, 1st Floor',
    reportNote: 'Vaccination certificate is updated immediately.',
    visitNote: '15 min visit · Immunization Clinic, 1st Floor',
  ),
};

// الكلاس ده مسؤول عن التواصل مع Supabase وجلب التخصصات والدكاترة والخدمات
class HospitalCatalog {
  // عميل Supabase المستخدم في تنفيذ استعلامات الجداول
  static final _supabase = Supabase.instance.client;

  // هنا بنجيب كل التخصصات الطبية من جدول medical_specialties بالترتيب
  static Future<List<SpecialtyModel>> fetchSpecialties() async {
    final rows = await _supabase
        .from('medical_specialties')
        .select()
        .order('specialty_id', ascending: true);
    return rows.map((row) => SpecialtyModel.fromMap(row)).toList();
  }

  // الدالة دي بتجيب كل الدكاترة من جدول doctors في Supabase علشان نقدر نبحث فيهم من الصفحة الرئيسية
  static Future<List<DoctorModel>> fetchAllDoctors() async {
    final rows = await _supabase
        .from('doctors')
        .select()
        .order('doctor_id', ascending: true);
    return rows.map((row) => DoctorModel.fromMap(row)).toList();
  }

  // الدالة دي بتوحد الحروف العربية المتشابهة (زي أ/إ/آ -> ا و ة -> ه) علشان البحث بالعربي يطلع نتائج صح
  static String _normalizeForSearch(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  // الدالة دي بتفحص كلمة البحث هل هي موجودة في أي نص بالإنجليزي أو في ترجمته العربية
  static bool matchesSearch(String query, List<String> englishFields) {
    // بننظف كلمة البحث الأول ونوحد الحروف العربية
    final normalizedQuery = _normalizeForSearch(query);
    // لو مربع البحث فاضي بنرجع true علشان نعرض كل العناصر من غير فلترة
    if (normalizedQuery.isEmpty) return true;

    // بنلف على كل الحقول اللي عايزين نبحث جواها (زي الاسم والوصف)
    for (final field in englishFields) {
      if (field.isEmpty) continue;
      // بنجهز النسخة الإنجليزية والنسخة العربية المترجمة من نفس الحقل للمقارنة
      final en = _normalizeForSearch(field);
      final ar = _normalizeForSearch(AppLocalizations.tr(field, arabic: true));
      // لو الكلمة موجودة في الإنجليزي أو العربي بنرجع true فوراً
      if (en.contains(normalizedQuery) || ar.contains(normalizedQuery)) {
        return true;
      }
    }
    return false;
  }

  // هنا بنجيب الدكاترة التابعين لتخصص معين من جدول doctors
  static Future<List<DoctorModel>> fetchDoctorsBySpecialty(
    int specialtyId,
  ) async {
    final rows = await _supabase
        .from('doctors')
        .select()
        .eq('specialty_id', specialtyId)
        .order('doctor_id', ascending: true);
    return rows.map((row) => DoctorModel.fromMap(row)).toList();
  }

  // هنا بنجيب بيانات دكتور واحد برقم الـ doctor_id بتاعه
  static Future<DoctorModel?> fetchDoctorById(int doctorId) async {
    final row = await _supabase
        .from('doctors')
        .select()
        .eq('doctor_id', doctorId)
        .maybeSingle();
    if (row == null) return null;
    return DoctorModel.fromMap(row);
  }

  // هنا بنجيب كل الخدمات الصحية المتاحة من جدول services بالترتيب
  static Future<List<ServiceModel>> fetchServices() async {
    final rows = await _supabase
        .from('services')
        .select()
        .order('service_id', ascending: true);
    return rows.map((row) => ServiceModel.fromMap(row)).toList();
  }

  // الدالة دي بتحول الوقت من صيغة 12 ساعة (زي 10:30 AM) لصيغة 24 ساعة وتحسب وقت النهاية حسب المدة
  static ({String startTime, String endTime}) formatTimeRange(
    String time12h, {
    int durationMinutes = 30,
  }) {
    // بنستخرج الساعة والدقيقة وفترة الصباح/المساء (AM/PM) باستخدام RegExp
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
        .firstMatch(time12h.trim());
    int hour = 10;
    int minute = 30;
    // لو النص طابق الصيغة، بنحوله لنظام 24 ساعة (مثلاً 1 PM بتبقى 13 و 12 AM بتبقى 0)
    if (match != null) {
      hour = int.parse(match.group(1)!);
      minute = int.parse(match.group(2)!);
      final period = match.group(3)!.toUpperCase();
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
    }
    // بنحسب وقت البداية وبعدين نزود عليه مدة الكشف أو الخدمة علشان نطلع وقت النهاية
    final start = DateTime(2026, 1, 1, hour, minute);
    final end = start.add(Duration(minutes: durationMinutes));
    // دالة مساعدة بترجع الوقت بصيغة HH:mm:ss اللي قاعدة بيانات Supabase بتقبلها
    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:00';
    return (startTime: fmt(start), endTime: fmt(end));
  }
}
