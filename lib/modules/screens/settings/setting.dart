import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/locale_notifier.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';
import '../home/home_screen.dart';
import 'package:grand_hospital_app/modules/theme_notifier.dart';

// الصفحة دي مسؤولة عن إعدادات التطبيق (الإشعارات، الوضع الليلي، اللغة)
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة الإعدادات
class _SettingsScreenState extends State<SettingsScreen> {
  // رقم عنصر Settings في شريط التنقل السفلي ومتغيرات الإعدادات
  int _currentIndex = 3;

  bool _notificationsEnabled = notificationService.isEnabled;
  bool _darkModeEnabled = themeNotifier.isDark;
  bool _arabicLanguageEnabled = localeNotifier.isArabic;

  // أول ما الصفحة تفتح بنحمل الإعدادات المحفوظة
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // الدالة دي بتقرأ الإعدادات المحفوظة من الخدمات
  Future<void> _loadSettings() async {
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = notificationService.isEnabled;
      _darkModeEnabled = themeNotifier.isDark;
      _arabicLanguageEnabled = localeNotifier.isArabic;
    });
  }

  // الدالة دي بتحدث حالة الإشعارات، تحفظها في NotificationService، وتعرض SnackBar تأكيد تحت الشاشة
  Future<void> _toggleNotifications(bool value) async {
    setState(() {
      _notificationsEnabled = value;
    });
    await notificationService.setEnabled(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            value ? 'Notifications enabled' : 'Notifications disabled',
          ),
        ),
        backgroundColor: value ? AppColors.primary : AppColors.greyText,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // الدالة دي بتفتح نافذة فيها تفاصيل الخصوصية والشروط
  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            context.tr('Privacy & Terms'),
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            context.tr(
              'Your personal and medical appointment data is handled securely to manage your care at Grand Hospital.',
            ),
            style: TextStyle(
              color: AppColors.greyText,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                context.tr('OK'),
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // هنا بنبني شكل الصفحة والألوان
  @override
  Widget build(BuildContext context) {
    // منع الرجوع بزر الرجوع في الهاتف والاكتفاء بالتنقل عبر شريط التنقل السفلي
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,

        // الشريط العلوي للصفحة
        appBar: AppBar(
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: false,
          title: Text(
            context.tr('Settings'),
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // محتوى الصفحة الرئيسي
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Preferences'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),

                const SizedBox(height: 12),

                // 1. الإشعارات
                _buildSwitchTile(
                  icon: Icons.notifications_outlined,
                  title: context.tr('Notifications'),
                  subtitle: context.tr('Manage appointment alerts and updates'),
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                ),

                const SizedBox(height: 12),

                // 2. سويتش الوضع الليلي: بيحدث الحالة المحلية ويغير الثيم في التطبيق كله عبر themeNotifier
                _buildSwitchTile(
                  icon: Icons.dark_mode_outlined,
                  title: context.tr('Dark Mode'),
                  subtitle: context.tr('App theme appearance'),
                  value: _darkModeEnabled,
                  onChanged: (value) async {
                    setState(() => _darkModeEnabled = value);
                    await themeNotifier.setDark(value);
                  },
                ),

                const SizedBox(height: 12),

                // 3. سويتش اللغة العربية: بيبدل اللغة واتجاه الشاشة من اليمين لليسار عبر localeNotifier
                _buildSwitchTile(
                  icon: Icons.translate,
                  title: context.tr('Arabic Language'),
                  subtitle: context.tr('Switch app language'),
                  value: _arabicLanguageEnabled,
                  onChanged: (value) async {
                    setState(() {
                      _arabicLanguageEnabled = value;
                    });
                    await localeNotifier.setArabic(value);
                  },
                ),

                const SizedBox(height: 22),

                Text(
                  context.tr('More'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),

                const SizedBox(height: 12),

                // 4. الخصوصية والشروط
                _buildActionTile(
                  icon: Icons.privacy_tip_outlined,
                  title: context.tr('Privacy & Terms'),
                  subtitle: context.tr('View data and care privacy details'),
                  onTap: _showPrivacyDialog,
                ),

                const SizedBox(height: 12),

                // 5. إصدار التطبيق
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          context.tr('Grand Hospital App'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                      Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // شريط التنقل السفلي
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.greyText,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            // الجزء ده مسؤول عن التنقل بين صفحات الناف بار السفلي
            switch (index) {
              case 0:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
                break;
              case 1:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyAppointmentsScreen(),
                  ),
                  (route) => false,
                );
                break;
              case 2:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HealthcareServicesScreen(),
                  ),
                  (route) => false,
                );
                break;
              case 3:
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                  (route) => false,
                );
                break;
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.home),
              ),
              label: context.tr('Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.calendar_month),
              ),
              label: context.tr('Appointments'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.grid_view_outlined),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.grid_view),
              ),
              label: context.tr('Services'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person),
              ),
              label: context.tr('Profile'),
            ),
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني كارت إعدادات فيه زرار Switch للتشغيل والإيقاف
  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // الدالة دي بتبني كارت إعدادات بيتفتح لما نضغط عليه
  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.greyText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              context.forwardChevronIcon,
              color: AppColors.greyText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}