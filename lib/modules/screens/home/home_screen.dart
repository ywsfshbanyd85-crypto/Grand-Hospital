import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import 'package:grand_hospital_app/modules/hospital_catalog.dart';
import 'package:grand_hospital_app/modules/notification_service.dart';
import 'package:grand_hospital_app/modules/screens/doctor_details/doctor_details_screen.dart';
import 'package:grand_hospital_app/modules/screens/doctors_list/doctors_list_screen.dart';
import 'package:grand_hospital_app/modules/screens/my%20appointments/my_appointments.dart';
import 'package:grand_hospital_app/modules/screens/profile/profile.dart';
import 'package:grand_hospital_app/modules/screens/settings/setting.dart';
import 'package:grand_hospital_app/modules/screens/specialties/healthcare_services.dart';
import '../specialties/medical_specialties.dart';

// الصفحة الرئيسية للتطبيق بعد تسجيل الدخول
class HomeScreen extends StatefulWidget {
  final String? userName;

  const HomeScreen({super.key, this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// الكلاس ده مسؤول عن إدارة حالة الصفحة الرئيسية
class _HomeScreenState extends State<HomeScreen> {
  // متغيرات الحالة (رقم التاب واسم المستخدم وبيانات البحث من Supabase)
  int _currentIndex = 0;
  String _userName = '';
  List<SpecialtyModel> _specialties = const [];
  DoctorModel? _featuredDoctor;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // أول ما الصفحة تفتح بنجهز اسم المستخدم أو نجيبه من الذاكرة
  @override
  void initState() {
    super.initState();
    _userName = widget.userName ?? '';
    if (_userName.isEmpty) {
      _fetchUserName();
    }
    _loadHomeData();
  }

  // تنظيف متحكم البحث لما الصفحة تتقفل
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // جلب التخصصات والدكتور المميز من Supabase عشان الصفحة والبحث يشتغلوا بيهم
  Future<void> _loadHomeData() async {
    try {
      final specs = await HospitalCatalog.fetchSpecialties();
      final featured = await HospitalCatalog.fetchDoctorById(1);
      if (mounted) {
        setState(() {
          _specialties = specs;
          _featuredDoctor = featured;
        });
      }
    } catch (_) {}
  }

  // فتح قائمة الدكاترة لتخصص معين بالاعتماد على بيانات Supabase
  Future<void> _openSpecialtyById(int id, String fallbackName, IconData icon) async {
    SpecialtyModel? found;
    for (final s in _specialties) {
      if (s.specialtyId == id) {
        found = s;
        break;
      }
    }
    found ??= SpecialtyModel(
      specialtyId: id,
      specialtyName: fallbackName,
      description: '',
      icon: icon,
    );
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorsListScreen(specialty: found!),
      ),
    );
  }

  // الدالة دي بتجيب اسم المستخدم المحفوظ على الجهاز لو مش متبعت
  Future<void> _fetchUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name') ?? '';
    if (name.isNotEmpty && mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  // الدالة دي بتفتح نافذة الإشعارات من تحت (Bottom Sheet)
  void _showNotificationsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return ListenableBuilder(
              listenable: notificationService,
              builder: (context, _) {
                final items = notificationService.notifications;
                final isEnabled = notificationService.isEnabled;
                final unread = notificationService.unreadCount;

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.tr('Notifications'),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                          if (unread > 0)
                            TextButton(
                              onPressed: notificationService.markAllAsRead,
                              child: Text(
                                context.tr('Mark all as read'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          if (items.isNotEmpty)
                            TextButton(
                              onPressed: notificationService.clearAll,
                              child: Text(
                                context.tr('Clear all'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // لو المستخدم قفل الإشعارات من الإعدادات بنعرض تنبيه وزرار يوديه لصفحة الإعدادات يفتحها
                    if (!isEnabled)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('Notifications are turned off'),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.tr(
                                      'Enable notifications in Settings to receive booking alerts.',
                                    ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.greyText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(sheetContext);
                                Navigator.pushAndRemoveUntil(
                                  this.context,
                                  MaterialPageRoute(
                                    builder: (_) => const SettingsScreen(),
                                  ),
                                  (route) => false,
                                );
                              },
                              child: Text(
                                context.tr('Open Settings'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Divider(height: 1, color: AppColors.border),
                    // Expanded بتعرض إما رسالة "مفيش إشعارات" لو القائمة فاضية أو قائمة الإشعارات في ListView
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    size: 52,
                                    color: AppColors.greyText
                                        .withValues(alpha: 0.45),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    context.tr('No notifications yet'),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyText,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  // لما يضغط على الإشعار بنعلمه إنه اتقرأ ونقفل القائمة ونوديه لصفحة مواعيدي
                                  onTap: () {
                                    notificationService.markAsRead(item.id);
                                    Navigator.pop(sheetContext);
                                    Navigator.pushAndRemoveUntil(
                                      this.context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const MyAppointmentsScreen(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: item.isRead
                                          ? AppColors.surface
                                          : AppColors.cardBackground,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: item.isRead
                                            ? AppColors.border
                                            : AppColors.primary
                                                .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: item.isCancelled
                                                ? Colors.red
                                                    .withValues(alpha: 0.12)
                                                : AppColors.greenBackground,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            item.isCancelled
                                                ? Icons.event_busy_rounded
                                                : Icons.event_available_rounded,
                                            color: item.isCancelled
                                                ? Colors.red
                                                : AppColors.greenText,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.formattedTitle(
                                                        context.isArabic,
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 13.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: item.isCancelled
                                                            ? Colors.red
                                                            : AppColors
                                                                .greenText,
                                                      ),
                                                    ),
                                                  ),
                                                  if (!item.isRead)
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 7,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors.primary,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Text(
                                                        context.tr('New'),
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                item.formattedMessage(
                                                  context.isArabic,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                item.isCancelled
                                                    ? '${context.tr(item.doctorName)} · ${context.tr(item.specialty)} · ${context.digitsAr(item.reference)}'
                                                    : '${context.tr(item.specialty)} · ${context.digitsAr(item.reference)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.greyText,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${context.trDate(item.date)} · ${context.trTime(item.time)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.greyText,
                                                ),
                                              ),
                                            ],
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
              },
            );
          },
        );
      },
    );
  }

  // هنا بنبني شكل الصفحة والألوان
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // --- شريط العنوان ---
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          context.tr('Grand Hospital'),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          ListenableBuilder(
            listenable: notificationService,
            builder: (context, _) {
              final unread = notificationService.unreadCount;
              final enabled = notificationService.isEnabled;
              return IconButton(
                onPressed: _showNotificationsSheet,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      enabled
                          ? Icons.notifications_none
                          : Icons.notifications_off_outlined,
                      color: AppColors.darkText,
                    ),
                    if (enabled && unread > 0)
                      Positioned(
                        right: -3,
                        top: -3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            context.digitsAr(unread > 9 ? '9+' : '$unread'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      // --- محتوى الصفحة ---
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- الترحيب ومربع البحث ---
              Text(
                context.trWelcome(_userName),
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.greyText,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('How can we help you?'),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim()),
                style: TextStyle(color: AppColors.darkText),
                decoration: InputDecoration(
                  hintText: context.tr('Search specialties'),
                  hintStyle: TextStyle(color: AppColors.greyText),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.greyText,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close, color: AppColors.greyText),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // لو المستخدم كتب كلمة بحث بنعرض النتائج المطابقة، ولو فاضي بنعرض الصفحة الرئيسية العادية
              if (_searchQuery.isNotEmpty)
                _buildSearchResults(context)
              else ...[

              // --- سلايدر الصور ---
              _buildSectionHeader(
                context.tr('Your Health, Our Priority'),
                '',
              ),
              const SizedBox(height: 12),
              const ImageSliderWithIndicator(),
              const SizedBox(height: 24),

              // --- قسم التخصصات الطبية ---
              _buildSectionHeader(
                context.tr('Medical specialties'),
                context.tr('See all'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MedicalSpecialtiesScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSpecialty(
                    context,
                    Icons.medical_services_outlined,
                    context.tr('Internal Medicine'),
                    onTap: () => _openSpecialtyById(
                      1,
                      'Internal Medicine',
                      Icons.medical_services_outlined,
                    ),
                  ),
                  _buildSpecialty(
                    context,
                    Icons.monitor_heart_outlined,
                    context.tr('Cardiology'),
                    onTap: () => _openSpecialtyById(
                      3,
                      'Cardiology',
                      Icons.monitor_heart_outlined,
                    ),
                  ),
                  _buildSpecialty(
                    context,
                    Icons.child_care,
                    context.tr('Pediatrics'),
                    onTap: () => _openSpecialtyById(
                      4,
                      'Pediatrics',
                      Icons.child_care,
                    ),
                  ),
                  _buildSpecialty(
                    context,
                    Icons.psychology_outlined,
                    context.tr('Neurology'),
                    onTap: () => _openSpecialtyById(
                      2,
                      'Neurology',
                      Icons.psychology_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // --- قسم الأطباء ---
              _buildSectionHeader(
                context.tr('Our doctors'),
                context.tr('See all'),
                onTap: () => _openSpecialtyById(
                  1,
                  'Internal Medicine',
                  Icons.medical_services_outlined,
                ),
              ),
              const SizedBox(height: 18),
              InkWell(
                onTap: () async {
                  final doc = _featuredDoctor ??
                      await HospitalCatalog.fetchDoctorById(1);
                  if (!context.mounted || doc == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DoctorDetailsScreen(
                        doctor: doc,
                        specialtyName: 'Internal Medicine',
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        _featuredDoctor?.imagePath ?? 'images/01_Ahmed_Gabr.png',
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(
                            _featuredDoctor?.fullName ?? 'Dr. Ahmed Gabr',
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('Internal Medicine'),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.greyText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr(
                            '${_featuredDoctor?.experience ?? '12 years'} of experience · Available today',
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- قسم الخدمات الصحية ---
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HealthcareServicesScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.document_scanner_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Healthcare services'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr('Radiology, lab tests and more'),
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.greyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              ],
            ],
          ),
        ),
      ),

      // --- شريط التنقل السفلي ---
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
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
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
    );
  }

  // هنا بنعرض نتائج البحث في الهوم (التخصصات الطبية فقط) سواء المستخدم بحث بالعربي أو الإنجليزي
  Widget _buildSearchResults(BuildContext context) {
    // بنفلتر التخصصات الطبية اللي اسمها أو وصفها بيطابق كلمة البحث
    final matchedSpecialties = _specialties
        .where(
          (s) => HospitalCatalog.matchesSearch(
            _searchQuery,
            [s.specialtyName, s.description],
          ),
        )
        .toList();

    // لو مفيش أي تخصص طلع في البحث، بنعرض للمستخدم رسالة إنه مفيش نتائج
    if (matchedSpecialties.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Text(
            context.tr('No results found'),
            style: TextStyle(fontSize: 15, color: AppColors.greyText),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // لو فيه تخصصات مطابقة بنعرض قسم التخصصات، ولما يضغط على تخصص بننقله لقائمة دكاترته
        if (matchedSpecialties.isNotEmpty) ...[
          Text(
            context.tr('Specialties'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 10),
          // حلقة تكرار بتمر على كل تخصص طلع في البحث وبتعرض له كارت قابل للضغط
          for (final spec in matchedSpecialties) ...[
            // InkWell بتخلي الكارت يتضغط عليه وتنقل المستخدم لقائمة الدكاترة الخاصة بالتخصص ده
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DoctorsListScreen(specialty: spec),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                // Row بترتب أيقونة التخصص واسمه ووصفه وسهم الدخول جنب بعض بالعرض
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(spec.icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    // Expanded بتخلي اسم التخصص ووصفه ياخدوا باقي العرض المتاح في الكارت
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(spec.specialtyName),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(spec.description),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.greyText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(context.forwardChevronIcon, color: AppColors.greyText),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  // الدالة دي بتبني أيقونة واسم كل تخصص طبي في الصفحة الرئيسية
  Widget _buildSpecialty(
    BuildContext context,
    IconData icon,
    String title, {
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 72,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: AppColors.darkText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // الدالة دي بتبني عنوان كل قسم مع زرار See all لو موجود
  Widget _buildSectionHeader(
    String title,
    String action, {
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: Text(
            action,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// الكلاس ده مسؤول عن سلايدر الصور الترويجية والمؤشر اللي تحته
class ImageSliderWithIndicator extends StatefulWidget {
  const ImageSliderWithIndicator({super.key});

  @override
  State<ImageSliderWithIndicator> createState() =>
      _ImageSliderWithIndicatorState();
}

// الكلاس ده مسؤول عن إدارة حالة السلايدر وتقليب الصور
class _ImageSliderWithIndicatorState extends State<ImageSliderWithIndicator> {
  // متغيرات الحالة والكنترولر بتاع السلايدر
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  // بنقفل الكنترولر لما السلايدر يتشال من الشاشة
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // هنا بنبني شكل السلايدر والنقط اللي تحته
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // PageView بتسمح للمستخدم يقلب بين صور البانر بالعرض، وonPageChanged بتحدث رقم الصورة الحالية
        SizedBox(
          height: 180,
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('images/banner_1.png', fit: BoxFit.cover),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('images/banner_2.png', fit: BoxFit.cover),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // النقط اللي تحت السلايدر: النقطة الخاصة بالصورة المفتوحة بتطول وتتلون بالأزرق بفضل AnimatedContainer
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentIndex == index ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: _currentIndex == index
                    ? AppColors.primary
                    : AppColors.greyText.withValues(alpha: 0.3),
              ),
            );
          }),
        ),
      ],
    );
  }
}