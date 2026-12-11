import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/locale_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

// مفتاح عام للوصول للـ Navigator من أي مكان في التطبيق لعرض إشعارات الشاشة
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

// الكلاس ده بيمثل بيانات الإشعار الواحد سواء تأكيد حجز أو إلغاء
class AppNotification {
  final String id;
  final String type; // نوع الإشعار: doctor أو service أو cancelled
  final String doctorName;
  final String specialty;
  final String date;
  final String time;
  final String reference;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    this.type = 'doctor',
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.reference,
    required this.createdAt,
    this.isRead = false,
  });

  bool get isCancelled => type == 'cancelled';
  bool get isService => type == 'service';

  // الفنكشن دي بتحدد عنوان الإشعار حسب حالته ولغة التطبيق
  String formattedTitle(bool isArabic) {
    return AppLocalizations.tr(
      isCancelled ? 'Booking Cancelled' : 'Booking Confirmed',
      arabic: isArabic,
    );
  }

  // الفنكشن دي بتجهز نص رسالة الإشعار للمستخدم
  String formattedMessage(bool isArabic) {
    if (isCancelled) {
      return AppLocalizations.tr(
        'Your booking has been cancelled successfully',
        arabic: isArabic,
      );
    }
    if (isService) {
      return AppLocalizations.trBookedService(doctorName, arabic: isArabic);
    }
    return AppLocalizations.trBookedWithDoctor(doctorName, arabic: isArabic);
  }

  // تحويل بيانات الإشعار لـ Map علشان نقدر نحفظها في SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'doctorName': doctorName,
        'specialty': specialty,
        'date': date,
        'time': time,
        'reference': reference,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  // بناء كائن إشعار من البيانات المحفوظة
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'doctor',
      doctorName: json['doctorName']?.toString() ?? '',
      specialty: json['specialty']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }
}

// الكلاس ده مسؤول عن إدارة الإشعارات وحفظها وعرض البانر العلوي
class NotificationService extends ChangeNotifier {
  static const String _enabledKey = 'notifications_enabled';
  static const String _notificationsKey = 'app_notifications';

  bool _isEnabled = true;
  bool get isEnabled => _isEnabled;

  final List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  OverlayEntry? _activeOverlay;

  // الفنكشن دي بتحمل الإشعارات المحفوظة وإعداد التفعيل عند تشغيل التطبيق
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool(_enabledKey) ?? true;

    final rawList = prefs.getString(_notificationsKey);
    _notifications.clear();
    if (rawList != null && rawList.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawList);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              _notifications.add(AppNotification.fromJson(item));
            } else if (item is Map) {
              _notifications.add(
                AppNotification.fromJson(Map<String, dynamic>.from(item)),
              );
            }
          }
        }
      } catch (_) {
        // لو البيانات المخزنة فيها مشكلة بنتجاهلها عشان التطبيق ما يقفش
      }
    }
    notifyListeners();
  }

  // حفظ قائمة الإشعارات محلياً على الجهاز
  Future<void> _persistNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_notifications.map((n) => n.toJson()).toList());
    await prefs.setString(_notificationsKey, encoded);
  }

  // تفعيل أو إيقاف الإشعارات وحفظ الاختيار
  Future<void> setEnabled(bool value) async {
    _isEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  // تعليم إشعار معين إنه اتقرأ
  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
      await _persistNotifications();
    }
  }

  // تعليم كل الإشعارات إنها اتقرت
  Future<void> markAllAsRead() async {
    bool changed = false;
    for (final n in _notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      await _persistNotifications();
    }
  }

  // مسح كل الإشعارات المحفوظة
  Future<void> clearAll() async {
    if (_notifications.isEmpty) return;
    _notifications.clear();
    notifyListeners();
    await _persistNotifications();
  }

  // إرسال إشعار عند تأكيد حجز مع دكتور
  Future<void> notifyDoctorBooking({
    required String doctorName,
    required String specialty,
    required String date,
    required String time,
    required String reference,
    BuildContext? context,
  }) {
    return _emitNotification(
      type: 'doctor',
      name: doctorName,
      specialty: specialty,
      date: date,
      time: time,
      reference: reference,
      context: context,
    );
  }

  // إرسال إشعار عند تأكيد حجز خدمة طبية
  Future<void> notifyServiceBooking({
    required String serviceName,
    required String subtitle,
    required String date,
    required String time,
    required String reference,
    BuildContext? context,
  }) {
    return _emitNotification(
      type: 'service',
      name: serviceName,
      specialty: subtitle,
      date: date,
      time: time,
      reference: reference,
      context: context,
    );
  }

  // إرسال إشعار عند إلغاء حجز
  Future<void> notifyBookingCancelled({
    required String name,
    required String specialty,
    required String date,
    required String time,
    required String reference,
    BuildContext? context,
  }) {
    return _emitNotification(
      type: 'cancelled',
      name: name,
      specialty: specialty,
      date: date,
      time: time,
      reference: reference,
      context: context,
    );
  }

  // الفنكشن دي بتسجل الإشعار وبتعرض البانر لو الإشعارات مفعلة
  Future<void> _emitNotification({
    required String type,
    required String name,
    required String specialty,
    required String date,
    required String time,
    required String reference,
    BuildContext? context,
  }) async {
    // لو المستخدم قفل الإشعارات من الإعدادات مش بنسجل ولا نعرض إشعارات جديدة
    if (!_isEnabled) return;

    final notification = AppNotification(
      id: '${DateTime.now().microsecondsSinceEpoch}_$reference',
      type: type,
      doctorName: name,
      specialty: specialty,
      date: date,
      time: time,
      reference: reference,
      createdAt: DateTime.now(),
    );

    _notifications.insert(0, notification);
    notifyListeners();
    await _persistNotifications();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTopBanner(
        notification: notification,
        context: context,
      );
    });
  }

  void _dismissActiveOverlay() {
    _activeOverlay?.remove();
    _activeOverlay = null;
  }

  // الدالة دي بتبني وتجهز إشعار تأكيد الحجز أو الإلغاء وتعرضه فوق الشاشة
  void _showTopBanner({
    required AppNotification notification,
    BuildContext? context,
  }) {
    final overlay = appNavigatorKey.currentState?.overlay ??
        (context != null && context.mounted
            ? Overlay.maybeOf(context, rootOverlay: true)
            : null);
    if (overlay == null || !overlay.mounted) return;

    _dismissActiveOverlay();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _TopNotificationBanner(
        notification: notification,
        onDismiss: () {
          if (_activeOverlay == entry) {
            _dismissActiveOverlay();
          } else {
            entry.remove();
          }
        },
      ),
    );

    _activeOverlay = entry;
    overlay.insert(entry);
  }
}

// الويدجت ده مسؤول عن شكل وحركة البانر اللي بيظهر فوق الشاشة
class _TopNotificationBanner extends StatefulWidget {
  final AppNotification notification;
  final VoidCallback onDismiss;

  const _TopNotificationBanner({
    required this.notification,
    required this.onDismiss,
  });

  @override
  State<_TopNotificationBanner> createState() => _TopNotificationBannerState();
}

// الحالة الخاصة بالبانر وإدارة الأنيميشن ومؤقت الإغلاق التلقائي
class _TopNotificationBannerState extends State<_TopNotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoDismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();

    _autoDismissTimer = Timer(const Duration(seconds: 4), _dismiss);
  }

  Future<void> _dismiss() async {
    if (_dismissing) return;
    _dismissing = true;
    _autoDismissTimer?.cancel();
    if (mounted) {
      await _controller.reverse();
    }
    widget.onDismiss();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // الدالة دي بتبني شكل البانر العلوي وألوانه حسب حالة الإشعار (تأكيد ولا إلغاء)
  @override
  Widget build(BuildContext context) {
    final isArabic = localeNotifier.isArabic;
    final topPadding = MediaQuery.of(context).padding.top + 10;
    final n = widget.notification;

    final isCancelled = n.isCancelled;
    final accentColor = isCancelled ? Colors.red : AppColors.greenText;
    final iconBgColor = isCancelled
        ? Colors.red.withValues(alpha: 0.12)
        : AppColors.greenBackground;
    final borderColor = isCancelled
        ? Colors.red.withValues(alpha: 0.35)
        : AppColors.primary.withValues(alpha: 0.35);

    final title = n.formattedTitle(isArabic);
    final message = n.formattedMessage(isArabic);
    final dateText = AppLocalizations.trDate(n.date, arabic: isArabic);
    final timeText = AppLocalizations.trTime(n.time, arabic: isArabic);
    final subtitleText = isCancelled
        ? '${AppLocalizations.tr(n.doctorName, arabic: isArabic)} · $dateText · $timeText'
        : '$dateText · $timeText';

    return Positioned(
      top: topPadding,
      left: 16,
      right: 16,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Material(
          color: Colors.transparent,
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Dismissible(
                key: UniqueKey(),
                direction: DismissDirection.up,
                onDismissed: (_) {
                  _autoDismissTimer?.cancel();
                  widget.onDismiss();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: iconBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isCancelled
                              ? Icons.event_busy_rounded
                              : Icons.notifications_active_rounded,
                          color: accentColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitleText,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.greyText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _dismiss,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.greyText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// نسخة واحدة من خدمة الإشعارات بنستخدمها في التطبيق كله
final notificationService = NotificationService();
