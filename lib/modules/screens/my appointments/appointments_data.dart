import 'package:flutter/material.dart';

// الكلاس ده بيمثل بيانات الموعد الواحد (دكتور أو خدمة)
class AppointmentModel {
  final String reference;
  final String doctorName;
  final String specialty;
  final String clinic;
  final String imagePath;
  final IconData? icon;
  final String date;
  final String time;

  // كونستراكتور لتجهيز بيانات الموعد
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

// الكلاس ده مسؤول عن إدارة قائمة المواعيد المحجوزة
class AppointmentsManager {
  // القائمة اللي بتتخزن فيها المواعيد مؤقتاً في التطبيق
  static final List<AppointmentModel> appointments = [];

  // الدالة دي بتضيف موعد جديد في أول القائمة
  static void addAppointment(AppointmentModel appointment) {
    appointments.insert(0, appointment);
  }

  // الدالة دي بتمسح موعد من القائمة
  static Future<void> removeAppointment(AppointmentModel item) async {
    appointments.remove(item);
  }
}
