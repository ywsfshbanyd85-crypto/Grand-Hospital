import 'package:flutter/material.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/settings/setting.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../auth/login_page.dart';
import '../home/home_screen.dart';

// الصفحة دي بتعرض الملف الشخصي للمريض وبيانات التواصل مع المستشفى
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة البروفايل
class _ProfileScreenState extends State<ProfileScreen> {
  // رقم عنصر Profile في شريط التنقل السفلي ومتغيرات بيانات المريض
  static const int _profileTabIndex = 3;
  int _currentIndex = _profileTabIndex;

  String _userName = '';
  String _userContact = '';
  bool _isLoading = true;

  // روابط التواصل والموقع الإلكتروني الرسمية للمستشفى
  static const String _facebookUrl =
      'https://www.facebook.com/GrandHospital177/?locale=ar_AR';
  static const String _whatsappUrl = 'https://wa.me/201211118701';
  static const String _websiteUrl = 'http://www.grand-hospital.com/';

  // أول ما الصفحة تفتح بنحمل بيانات المريض
  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // هنا بنجيب اسم المريض المحفوظ وبعدين نجيب باقي بياناته من Supabase
  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('user_name')?.trim() ?? '';

    if (savedName.isNotEmpty && mounted) {
      setState(() {
        _userName = savedName;
      });
    }

    try {
      if (savedName.isNotEmpty) {
        final supabase = Supabase.instance.client;
        final patient = await supabase
            .from('patients')
            .select()
            .eq('full_name', savedName)
            .limit(1)
            .maybeSingle();

        if (patient != null && mounted) {
          final email = patient['email']?.toString().trim() ?? '';
          final phone = patient['phone']?.toString().trim() ?? '';
          setState(() {
            _userName =
                patient['full_name']?.toString().trim().isNotEmpty == true
                ? patient['full_name'].toString().trim()
                : savedName;
            _userContact = email.isNotEmpty ? email : phone;
          });
        }
      }
    } catch (_) {
      // في حال عدم توفر اتصال أو اختلاف أسماء الأعمدة نكتفي بالاسم المحفوظ
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // الدالة دي بتفتح الروابط الخارجية زي فيسبوك وواتساب والموقع
  Future<void> _openExternalLink(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surface,
          content: Text(
            context.tr('Could not open link right now.'),
            style: TextStyle(color: AppColors.darkText),
          ),
        ),
      );
    }
  }

  // الدالة دي بتعمل تسجيل خروج وتمسح الاسم المحفوظ وترجع لصفحة الدخول
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  // الدالة دي مسؤولة عن التنقل لما المستخدم يضغط على شريط التنقل السفلي
  void _onBottomNavTap(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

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
          MaterialPageRoute(builder: (context) => const MyAppointmentsScreen()),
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
        break;
    }
  }

  // هنا بنبني شكل الصفحة والألوان
  @override
  Widget build(BuildContext context) {
    final displayName = _isLoading
        ? context.tr('Loading...')
        : (_userName.isNotEmpty ? _userName : context.tr('Guest Patient'));

    // منع الرجوع بزر الرجوع في الهاتف والاكتفاء بالتنقل عبر شريط التنقل السفلي
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // هيدر الصفحة بدون سهم رجوع لضمان التنقل عبر الناف بار فقط
              _buildHeader(),

              // محتوى الصفحة الرئيسي مع زر Log Out غير ثابت داخل السكرول
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // قسم الصورة والاسم والإيميل/التواصل والحالة
                      _buildProfileHero(displayName),
                      const SizedBox(height: 22),

                      // قسم Booking times
                      _buildSectionTitle(context.tr('Booking times')),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildProfileItem(
                          icon: Icons.calendar_month_outlined,
                          title: context.tr('My Appointments'),
                          subtitle: context.tr(
                            'View and manage your scheduled visits',
                          ),
                          onTap: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MyAppointmentsScreen(),
                              ),
                              (route) => false,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),

                      // قسم Contact Us
                      _buildSectionTitle(context.tr('Contact Us')),
                      const SizedBox(height: 10),
                      _buildContactCardSection(),
                      const SizedBox(height: 28),

                      // زر Log Out داخل المحتوى (غير ثابت)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded, size: 19),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            label: Text(
                              context.tr('Log Out'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),

              // شريط التنقل السفلي
              _buildBottomNavigationBar(),
            ],
          ),
        ),
      ),
    );
  }

  // الدالة دي بتبني الهيدر العلوي للصفحة
  Widget _buildHeader() {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Text(
              context.tr('Profile'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            // ===== الإضافة الجديدة: أيقونة الإعدادات =====
            const Spacer(),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
              icon: Icon(
                Icons.settings_outlined,
                color: AppColors.darkText,
                size: 24,
              ),
              tooltip: context.tr('Settings'),
            ),
            // ===== نهاية الإضافة =====
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني الجزء العلوي اللي فيه الصورة والاسم وحالة المريض
  Widget _buildProfileHero(String displayName) {
    return Column(
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Icon(
            Icons.person_rounded,
            size: 54,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          displayName,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _userContact.isNotEmpty
              ? _userContact
              : context.tr('Grand Hospital Patient Portal'),
          style: TextStyle(
            fontSize: 15,
            height: 22 / 15,
            color: AppColors.greyText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.greenBackground,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            context.tr('Active Patient'),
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

  // الدالة دي بتبني عنوان كل قسم في الصفحة
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            height: 24 / 18,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
      ),
    );
  }

  // الدالة دي بتبني كارت بيانات التواصل مع المستشفى
  Widget _buildContactCardSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.searchBackground, width: 1.5),
      ),
      child: Column(
        children: [
          _buildContactRow(
            icon: Icons.facebook,
            label: context.tr('Facebook'),
            value: context.tr('Grand Hospital Official Page'),
            onTap: () => _openExternalLink(_facebookUrl),
          ),
          const SizedBox(height: 14),
          _buildContactRow(
            icon: Icons.chat_bubble_outline_rounded,
            label: context.tr('WhatsApp'),
            value: context.tr('012 1111 8701 · Hospital Support'),
            onTap: () => _openExternalLink(_whatsappUrl),
          ),
          const SizedBox(height: 14),
          _buildContactRow(
            icon: Icons.language_rounded,
            label: context.tr('Website'),
            value: 'www.grand-hospital.com',
            onTap: () => _openExternalLink(_websiteUrl),
          ),
        ],
      ),
    );
  }

  // الدالة دي بتبني صف واحد جوه كارت التواصل
  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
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
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 14 / 11.5,
                      color: AppColors.greyText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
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
            Icon(
              context.isArabic
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: AppColors.greyText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني كارت عنصر في البروفايل زي مواعيدي
  Widget _buildProfileItem({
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
          border: Border.all(color: AppColors.searchBackground, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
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
                    style: TextStyle(fontSize: 12.5, color: AppColors.greyText),
                  ),
                ],
              ),
            ),
            Icon(
              context.isArabic
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: AppColors.greyText,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // الدالة دي بتبني شريط التنقل السفلي
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border, width: 0.6)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        onTap: _onBottomNavTap,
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
    );
  }
}