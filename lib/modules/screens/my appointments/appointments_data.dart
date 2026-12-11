import 'package:flutter/material.dart';

// الكلاس ده بيمثل نموذج (Model) لبيانات الموعد الواحد سواء كان حجز دكتور أو خدمة طبية
class AppointmentModel {
  // رقم الحجز المميز (زي GH-12345) علشان المريض يتابع بيه حجزه
  final String reference;
  // اسم الدكتور أو اسم الخدمة المحجوزة
  final String doctorName;
  // اسم التخصص الطبي أو الوصف المختصر للخدمة
  final String specialty;
  // اسم المستشفى والعيادة أو مكان تنفيذ الخدمة
  final String clinic;
  // مسار صورة الدكتور أو الخدمة في مجلد images
  final String imagePath;
  // أيقونة احتياطية بتظهر لو مفيش صورة متاحة
  final IconData? icon;
  // تاريخ الموعد المختار
  final String date;
  // وقت الموعد المختار
  final String time;

  // Constructor بيستقبل كل بيانات الموعد وقت إنشاء حجز جديد، والصورة اختيارية بقيمة فاضية مبدئياً
  AppointmentModel({
    required this.reference,
    required this.doctorName,
    required this.specialty,
    required this.clinic,
    this.imagePath = '',
    this.icon,
    required this.date,
    required this.time,
  });
}

// الكلاس ده بيدير قائمة المواعيد المحجوزة محلياً علشان تظهر فوراً في صفحة "مواعيدي"
class AppointmentsManager {
  // قائمة ثابتة (static) بتتشارك بين كل شاشات التطبيق وتخزن المواعيد المحجوزة في الجلسة الحالية
  static final List<AppointmentModel> appointments = [];

  // الدالة دي بتضيف الموعد الجديد في أول القائمة (index = 0) علشان أحدث حجز يظهر فوق الأول
  static void addAppointment(AppointmentModel appointment) {
    appointments.insert(0, appointment);
  }

  // الدالة دي بتمسح الموعد من القائمة لما المريض يلغي الحجز من صفحة مواعيدي
  static Future<void> removeAppointment(AppointmentModel item) async {
    appointments.remove(item);
  }
}
