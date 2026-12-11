import 'package:flutter/material.dart';
import 'locale_notifier.dart';

// الكلاس ده مسؤول عن ترجمة نصوص التطبيق والتواريخ والأرقام بين الإنجليزي والعربي
class AppLocalizations {
  AppLocalizations._();

  static const Map<String, String> _ar = {
    // نصوص البداية وشاشة الترحيب
    'Grand Hospital': 'مستشفى جراند',
    'Grand Hospital App': 'تطبيق مستشفى جراند',
    'Expert care. A healthier tomorrow.': 'رعاية متخصصة. لغدٍ أكثر صحة.',
    'Your health, in trusted hands': 'صحتك في أيدٍ أمينة',
    'Care that puts you first': 'رعاية تضعك أولاً',
    'Better care starts here.': 'رعاية أفضل تبدأ من هنا.',
    'Find trusted specialists, book your next visit and manage your care, all in one place.':
        'ابحث عن أطباء متخصصين موثوقين، واحجز زيارتك القادمة، وأدر رعايتك الصحية في مكان واحد.',
    'Secure, personal and always here for you.':
        'آمن، شخصي، ومتاح دائماً من أجلك.',
    'Get Started': 'ابدأ الآن',
    'Already have an account? ': 'لديك حساب بالفعل؟ ',

    // نصوص تسجيل الدخول وإنشاء الحساب
    'Login': 'تسجيل الدخول',
    'Welcome': 'مرحباً',
    'Log in to keep your care connected.': 'سجّل الدخول لمتابعة رعايتك الصحية.',
    'Email or phoen': 'البريد الإلكتروني أو رقم الهاتف',
    'Password': 'كلمة المرور',
    'Forgot Password?': 'نسيت كلمة المرور؟',
    'Log In': 'تسجيل الدخول',
    'New to Grand Hospital?': 'جديد في مستشفى جراند؟',
    'Create Account': 'إنشاء حساب',
    'Your medical information stays private.': 'تبقى معلوماتك الطبية سرية وآمنة.',
    'Please enter your email or phone number and password.':
        'يرجى إدخال البريد الإلكتروني أو رقم الهاتف وكلمة المرور.',
    'Email/phone number or password is incorrect':
        'البريد الإلكتروني / رقم الهاتف أو كلمة المرور غير صحيحة.',
    'Your care, your account': 'رعايتك، حسابك',
    'Tell us a little about yourself to get started.':
        'أخبرنا قليلاً عن نفسك للبدء.',
    'Full name': 'الاسم الكامل',
    'Enter the name': 'أدخل الاسم',
    'Phone number': 'رقم الهاتف',
    'Email': 'البريد الإلكتروني',
    'Enter your email': 'أدخل بريدك الإلكتروني',
    'Address': 'العنوان',
    'Enter the address': 'أدخل العنوان',
    'Date of birth': 'تاريخ الميلاد',
    'Select date': 'اختر التاريخ',
    'Select your date of birth': 'اختر تاريخ ميلادك',
    'Gender': 'النوع',
    'Select': 'اختر',
    'Male': 'ذكر',
    'Female': 'أنثى',
    'Use 8+ characters, including a number and a symbol.':
        'استخدم 8 أحرف على الأقل، بما في ذلك رقم ورمز.',
    'I agree to the Terms of Service and Privacy Policy, and consent to the use of my information for care.':
        'أوافق على شروط الخدمة وسياسة الخصوصية، وأوافق على استخدام معلوماتي لتقديم الرعاية.',
    'Please enter your full name.': 'يرجى إدخال الاسم الكامل.',
    'Please enter your phone number.': 'يرجى إدخال رقم الهاتف.',
    'Phone number must be exactly 11 digits.':
        'يجب أن يتكون رقم الهاتف من 11 رقماً بالضبط.',
    'Please enter your email.': 'يرجى إدخال البريد الإلكتروني.',
    'Email must end with @gmail.com':
        'يجب أن ينتهي البريد الإلكتروني بـ @gmail.com',
    'Please enter your address.': 'يرجى إدخال العنوان.',
    'Please select date.': 'يرجى اختيار التاريخ.',
    'Please select gender.': 'يرجى اختيار النوع.',
    'Password must be at least 8 characters long.':
        'يجب أن تكون كلمة المرور 8 أحرف على الأقل.',
    'Please agree to the Terms of Service and Privacy Policy.':
        'يرجى الموافقة على شروط الخدمة وسياسة الخصوصية.',
    'Account created successfully!': 'تم إنشاء الحساب بنجاح!',

    // عناصر شريط التنقل السفلي
    'Home': 'الرئيسية',
    'Appointments': 'المواعيد',
    'Services': 'الخدمات',
    'Settings': 'الإعدادات',
    'Profile': 'الملف الشخصي',

    // نصوص الصفحة الرئيسية
    'How can we help you?': 'كيف يمكننا مساعدتك؟',
    'Search doctors, specialties, services':
        'ابحث عن الأطباء والتخصصات والخدمات',
    'Your Health, Our Priority': 'صحتك، أولويتنا',
    'Medical specialties': 'التخصصات الطبية',
    'Medical Specialties': 'التخصصات الطبية',
    'See all': 'عرض الكل',
    'Our doctors': 'أطباؤنا',
    '12 years of experience · Available today': '12 سنة خبرة · متاح اليوم',
    'Healthcare services': 'خدمات الرعاية الصحية',
    'Healthcare Services': 'خدمات الرعاية الصحية',
    'Radiology, lab tests and more': 'الأشعة والتحاليل الطبية والمزيد',

    // نصوص صفحة الإعدادات
    'Preferences': 'التفضيلات',
    'Notifications': 'الإشعارات',
    'Manage appointment alerts and updates': 'إدارة تنبيهات وتحديثات المواعيد',
    'Appointment Reminders': 'تذكيرات المواعيد',
    'Remind me before scheduled visits': 'ذكّرني قبل الزيارات المجدولة',
    'Dark Mode': 'الوضع الداكن',
    'App theme appearance': 'مظهر التطبيق',
    'Arabic Language': 'اللغة العربية',
    'Switch app language': 'تبديل لغة التطبيق',
    'More': 'المزيد',
    'Privacy & Terms': 'الخصوصية والشروط',
    'View data and care privacy details': 'عرض تفاصيل خصوصية البيانات والرعاية',
    'Your personal and medical appointment data is handled securely to manage your care at Grand Hospital.':
        'يتم التعامل مع بياناتك الشخصية والطبية ومواعيدك بأمان تام لإدارة رعايتك في مستشفى جراند.',
    'OK': 'حسناً',

    // نصوص الإشعارات داخل التطبيق
    'Booking Confirmed': 'تم الحجز بنجاح',
    'Booking Cancelled': 'تم إلغاء الحجز',
    'Your booking has been cancelled successfully':
        'تم إلغاء حجزك بنجاح',
    'No notifications yet': 'لا توجد إشعارات حتى الآن',
    'Notifications are turned off': 'الإشعارات متوقفة حالياً',
    'Enable notifications in Settings to receive booking alerts.':
        'فعّل الإشعارات من الإعدادات لتلقي تنبيهات الحجز.',
    'Clear all': 'مسح الكل',
    'Mark all as read': 'تحديد الكل كمقروء',
    'New': 'جديد',
    'Just now': 'الآن',
    'Open Settings': 'فتح الإعدادات',
    'Notifications enabled': 'تم تفعيل الإشعارات',
    'Notifications disabled': 'تم إيقاف الإشعارات',

    // نصوص صفحة الملف الشخصي
    'Loading...': 'جارٍ التحميل...',
    'Guest Patient': 'مريض زائر',
    'Grand Hospital Patient Portal': 'بوابة المرضى بمستشفى جراند',
    'Active Patient': 'مريض نشط',
    'Booking times': 'أوقات الحجز',
    'My Appointments': 'مواعيدي',
    'View and manage your scheduled visits': 'عرض وإدارة زياراتك المجدولة',
    'Contact Us': 'تواصل معنا',
    'Facebook': 'فيسبوك',
    'Grand Hospital Official Page': 'الصفحة الرسمية لمستشفى جراند',
    'WhatsApp': 'واتساب',
    '012 1111 8701 · Hospital Support': '012 1111 8701 · دعم المستشفى',
    'Website': 'الموقع الإلكتروني',
    'Log Out': 'تسجيل الخروج',
    'Could not open link right now.': 'تعذر فتح الرابط الآن.',

    // نصوص صفحة مواعيدي
    'No appointments booked yet': 'لا توجد مواعيد محجوزة حتى الآن',
    'Confirmed': 'مؤكد',
    'Canceling the appointment': 'إلغاء الموعد',
    'Are you sure you want to cancel this appointment?':
        'هل أنت متأكد أنك تريد إلغاء هذا الموعد؟',
    'Need help with a booking? Call (202) 555-0100.':
        'هل تحتاج إلى مساعدة في الحجز؟ اتصل على (202) 555-0100.',

    // نصوص التخصصات الطبية
    'Find the right specialist for your needs.':
        'ابحث عن الطبيب المتخصص المناسب لاحتياجاتك.',
    'Search specialties': 'ابحث عن التخصصات',
    'Internal Medicine': 'الباطنة',
    'Adult health & ongoing care': 'صحة البالغين والرعاية المستمرة',
    'Neurology': 'المخ والأعصاب',
    'Imaging & diagnostic scans': 'تشخيص وعلاج أمراض الأعصاب',
    'Cardiology': 'القلب والأوعية الدموية',
    'Heart & vascular health': 'صحة القلب والأوعية الدموية',
    'Pediatrics': 'الأطفال',
    'Care for children & teens': 'رعاية الأطفال والمراهقين',
    'Orthopedics': 'العظام',
    'Bones, joints & movement': 'العظام والمفاصل والحركة',
    'Dermatology': 'الجلدية',
    'Skin, hair & nail health': 'صحة البشرة والشعر والأظافر',
    '3 doctors': '3 أطباء',

    // نصوص قائمة الدكاترة
    'Doctors List': 'قائمة الأطباء',
    'Search doctor name': 'ابحث باسم الطبيب',
    '3 specialists · Sorted by next availability':
        '3 أطباء متخصصين · مرتبون حسب أقرب موعد متاح',
    '9 years of experience': '9 سنوات خبرة',
    '12 years of experience': '12 سنة خبرة',
    '15 years of experience': '15 سنة خبرة',
    'Today, 10:30 AM': 'اليوم، 10:30 ص',
    'Today, 2:00 PM': 'اليوم، 2:00 م',
    'Tomorrow, 9:00 AM': 'غداً، 9:00 ص',
    '300 EGP  / consultation': '300 ج.م / استشارة',
    '400 EGP  / consultation': '400 ج.م / استشارة',
    '500 EGP  / consultation': '500 ج.م / استشارة',
    'Book': 'احجز',

    // أسماء الدكاترة بالصيغ الموجودة في التطبيق
    'Dr. Ahmed Gabr': 'د. أحمد جبر',
    'Dr. Dina Abdel Fattah': 'د. دينا عبد الفتاح',
    'Dr. Ibrahim Magdy': 'د. إبراهيم مجدي',
    'Dr. 03_Ibrahim_Magdy': 'د. إبراهيم مجدي',
    'Dr. Shadi Kamal': 'د. شادي كمال',
    'Dr. Andro Armia': 'د. أندرو أرميا',
    'Dr. Wael Mamdouh': 'د. وائل ممدوح',
    'Dr.Wael Mamdouhr': 'د. وائل ممدوح',
    'Dr. Rami Raafat': 'د. رامي رأفت',
    'Dr. Rami Raafa': 'د. رامي رأفت',
    'Dr. Yahya Zakaria': 'د. يحيى زكريا',
    'Dr.Yahya Zakaria': 'د. يحيى زكريا',
    'Dr. Amira El-Mohammadi': 'د. أميرة المحمدي',
    'Dr. Ahmed Hassan': 'د. أحمد حسن',
    'Dr. Mariam Adel': 'د. مريم عادل',
    'Dr. Omar Khaled': 'د. عمر خالد',
    'Dr. Mohamed Samir': 'د. محمد سمير',
    'Dr. Karim Ashraf': 'د. كريم أشرف',
    'Dr. Youssef Tarek': 'د. يوسف طارق',
    'Dr.Youssef Tarek': 'د. يوسف طارق',
    'Dr. Jessy Sharm': 'د. جيسي شارم',
    'Dr. Victor Michael': 'د. فيكتور مايكل',
    'Dr. Victor Michae': 'د. فيكتور مايكل',
    'Dr.Victor Michae': 'د. فيكتور مايكل',
    'Dr. Walter Jonathan': 'د. والتر جوناثان',
    'Dr.  Walter Jonathan': 'د. والتر جوناثان',
    ' Dr. Walter Jonathan': 'د. والتر جوناثان',

    // نصوص صفحة تفاصيل الدكتور
    'Doctor Details': 'تفاصيل الطبيب',
    'Accepting new patients': 'يستقبل مرضى جدد',
    '9 years': '9 سنوات',
    '12 years': '12 سنة',
    '15 years': '15 سنة',
    'Experience': 'الخبرة',
    'Patient rating': 'تقييم المرضى',
    'Patients treated': 'المرضى المعالجون',
    'About Dr. Ahmed': 'عن د. أحمد',
    'About Dr. Amira': 'عن د. أميرة',
    'About Dr. Andro': 'عن د. أندرو',
    'About Dr. Dina': 'عن د. دينا',
    'About Dr. Ibrahim': 'عن د. إبراهيم',
    'About Dr. Jessy': 'عن د. جيسي',
    'About Dr. Karim': 'عن د. كريم',
    'About Dr. Mariam': 'عن د. مريم',
    'About Dr. Mohamed': 'عن د. محمد',
    'About Dr. Omar': 'عن د. عمر',
    'About Dr. Rami': 'عن د. رامي',
    'About Dr. Shadi': 'عن د. شادي',
    'About Dr. Victor': 'عن د. فيكتور',
    'About Dr. Wael': 'عن د. وائل',
    'About Dr. Walter': 'عن د. والتر',
    'About Dr. Yahya': 'عن د. يحيى',
    'About Dr. Youssef': 'عن د. يوسف',
    'Compassionate, evidence-based care for adults, with a focus on preventive health and managing long-term conditions.':
        'رعاية طبية إنسانية مبنية على الأدلة العلمية، مع التركيز على الصحة الوقائية وإدارة الحالات المزمنة.',
    'Qualifications': 'المؤهلات العلمية',
    'MD · Board-certified in Internal Medicine':
        'دكتوراه في الطب · بورد في الباطنة',
    'MD · Board-certified in Neurology':
        'دكتوراه في الطب · بورد في المخ والأعصاب',
    'MD · Board-certified in Cardiology':
        'دكتوراه في الطب · بورد في القلب',
    'MD · Board-certified in Pediatrics':
        'دكتوراه في الطب · بورد في طب الأطفال',
    'MD · Board-certified in Orthopedics':
        'دكتوراه في الطب · بورد في جراحة العظام',
    'MD · Board-certified in Dermatology':
        'دكتوراه في الطب · بورد في الأمراض الجلدية',
    'Clinic': 'العيادة',
    'Grand Hospital · Outpatient Clinic':
        'مستشفى جراند · العيادات الخارجية',
    'Consultation fee': 'رسوم الكشف',
    '300 EGP ': '300 ج.م',
    '400 EGP ': '400 ج.م',
    '500 EGP ': '500 ج.م',
    'Book Appointment': 'احجز موعداً',

    // نصوص اختيار الموعد وتأكيد الحجز
    'Select Appointment': 'اختر الموعد',
    '300 EGP  · In-person consultation': '300 ج.م · استشارة حضورية',
    '400 EGP  · In-person consultation': '400 ج.م · استشارة حضورية',
    '500 EGP  · In-person consultation': '500 ج.م · استشارة حضورية',
    '300 EGP  consultation': 'استشارة 300 ج.م',
    '400 EGP  consultation': 'استشارة 400 ج.م',
    '500 EGP  consultation': 'استشارة 500 ج.م',
    'Choose a date': 'اختر التاريخ',
    'Available times': 'الأوقات المتاحة',
    'Your selected visit': 'الزيارة المختارة',
    '30-minute consultation · Outpatient Clinic':
        'استشارة لمدة 30 دقيقة · العيادات الخارجية',
    'Continue': 'متابعة',
    'Booking Success': 'تم الحجز بنجاح',
    "You're booked": 'تم تأكيد حجزك',
    'Your appointment is confirmed. We look forward to seeing you.':
        'تم تأكيد موعدك. نتطلع إلى رؤيتك.',
    'BOOKING REFERENCE': 'رقم مرجع الحجز',
    'Appointment': 'الموعد',
    'Time': 'الوقت',
    '30 minutes': '30 دقيقة',
    'Location': 'الموقع',
    'Grand Hospital\nOutpatient Clinic · Floor 2':
        'مستشفى جراند\nالعيادات الخارجية · الدور الثاني',
    'View My Appointments': 'عرض مواعيدي',
    'Back to Home': 'العودة للرئيسية',

    // أسماء أيام الأسبوع والشهور
    'Mon': 'الإثنين',
    'Tue': 'الثلاثاء',
    'Wed': 'الأربعاء',
    'Thu': 'الخميس',
    'Fri': 'الجمعة',
    'Sat': 'السبت',
    'Sun': 'الأحد',
    'Monday': 'الإثنين',
    'Tuesday': 'الثلاثاء',
    'Wednesday': 'الأربعاء',
    'Thursday': 'الخميس',
    'Friday': 'الجمعة',
    'Saturday': 'السبت',
    'Sunday': 'الأحد',
    'January': 'يناير',
    'February': 'فبراير',
    'March': 'مارس',
    'April': 'أبريل',
    'May': 'مايو',
    'June': 'يونيو',
    'July': 'يوليو',
    'August': 'أغسطس',
    'September': 'سبتمبر',
    'October': 'أكتوبر',
    'November': 'نوفمبر',
    'December': 'ديسمبر',

    // نصوص الخدمات الصحية وتفاصيلها وحجزها
    'Expert support for every step of your care.':
        'دعم متخصص في كل خطوة من خطوات رعايتك.',
    'Search healthcare services': 'ابحث عن الخدمات الصحية',
    'Explore our services': 'استكشف خدماتنا',
    '5 categories': '5 أقسام',
    'Service Details': 'تفاصيل الخدمة',
    'Estimated duration': 'المدة المتوقعة',
    'Service price': 'سعر الخدمة',
    'How to prepare': 'كيفية الاستعداد',
    'Service location': 'موقع الخدمة',
    'Book This Service': 'احجز هذه الخدمة',

    'Radiology & Imaging': 'الأشعة والتصوير الطبي',
    'X-ray, ultrasound, CT & MRI': 'الأشعة السينية والسونار والمقطعية والرنين',
    'X-ray, ultrasound, CT & MRI scans to support accurate diagnosis and treatment planning.':
        'فحوصات الأشعة السينية والسونار والمقطعية والرنين المغناطيسي لدعم التشخيص الدقيق وخطة العلاج.',
    'from 400 EGP': 'من 400 ج.م',
    'from 400 EGP  · Diagnostic scan': 'من 400 ج.م · فحص تشخيصي',
    '15–40 min': '15–40 دقيقة',
    '15–40 min scan · Radiology, Ground Floor':
        'فحص 15–40 دقيقة · قسم الأشعة، الدور الأرضي',
    'Grand Hospital · Radiology, Ground Floor':
        'مستشفى جراند · قسم الأشعة، الدور الأرضي',
    'Grand Hospital\nRadiology · Ground Floor':
        'مستشفى جراند\nقسم الأشعة · الدور الأرضي',
    '• Wear comfortable clothing and remove metal accessories.\n'
        '• Follow fasting instructions if required for your scan.\n'
        '• Tell the team if you may be pregnant or have implants.\n'
        '• Bring previous imaging reports and doctor referral.':
        '• ارتدِ ملابس مريحة وانزع الإكسسوارات المعدنية.\n'
        '• اتبع تعليمات الصيام إذا كان ذلك مطلوباً للفحص.\n'
        '• أبلغ الفريق الطبي في حال احتمال وجود حمل أو زرعات طبية.\n'
        '• أحضر تقارير الأشعة السابقة وتحويل الطبيب.',
    'Your report is usually ready within 24 hours.':
        'عادةً ما يكون تقريرك جاهزاً خلال 24 ساعة.',

    'Laboratory Tests': 'التحاليل الطبية',
    'Blood tests & health diagnostics': 'تحاليل الدم والفحوصات التشخيصية',
    'Blood tests & health diagnostics for accurate clinical evaluation and monitoring.':
        'تحاليل الدم والفحوصات التشخيصية للتقييم السريري الدقيق والمتابعة.',
    'from 150 EGP': 'من 150 ج.م',
    'from 150 EGP  · Lab analysis': 'من 150 ج.م · تحاليل معملية',
    '10–15 min': '10–15 دقيقة',
    '10–15 min visit · Main Lab, 1st Floor':
        'زيارة 10–15 دقيقة · المعمل الرئيسي، الدور الأول',
    'Grand Hospital · Main Lab, 1st Floor':
        'مستشفى جراند · المعمل الرئيسي، الدور الأول',
    'Grand Hospital\nMain Lab · Floor 1':
        'مستشفى جراند\nالمعمل الرئيسي · الدور الأول',
    '• Fast for 8–12 hours if requested for blood sugar or lipids.\n'
        '• Drink plain water to stay hydrated.\n'
        '• Avoid heavy exercise before sample collection.\n'
        '• Bring your ID and test request form.':
        '• صُم من 8 إلى 12 ساعة إذا طُلب ذلك لتحاليل السكر أو الدهون.\n'
        '• اشرب الماء العادي للحفاظ على الترطيب.\n'
        '• تجنب المجهود البدني الشاق قبل سحب العينة.\n'
        '• أحضر بطاقة الهوية واستمارة طلب التحليل.',

    'Health Checkups': 'الفحوصات الشاملة',
    'Preventive screening packages': 'باقات الفحص الطبي الوقائي',
    'Preventive screening packages designed for early detection and overall wellness.':
        'باقات فحص وقائية مصممة للكشف المبكر والحفاظ على الصحة العامة.',
    'from 800 EGP ': 'من 800 ج.م',
    'from 800 EGP  · Full checkup': 'من 800 ج.م · فحص شامل',
    '45–60 min': '45–60 دقيقة',
    '45–60 min checkup · Checkup Unit, 2nd Floor':
        'فحص 45–60 دقيقة · وحدة الفحص الشامل، الدور الثاني',
    'Grand Hospital · Checkup Unit, 2nd Floor':
        'مستشفى جراند · وحدة الفحص الشامل، الدور الثاني',
    'Grand Hospital\nCheckup Unit · Floor 2':
        'مستشفى جراند\nوحدة الفحص الشامل · الدور الثاني',
    '• Fast overnight (8–10 hours) with plain water allowed.\n'
        '• Get enough rest the night before your screening.\n'
        '• Bring previous medical records and current medications.\n'
        '• Wear comfortable clothing for routine checks.':
        '• صُم طوال الليل (8–10 ساعات) مع السماح بشرب الماء العادي.\n'
        '• احصل على قسط كافٍ من الراحة في الليلة السابقة للفحص.\n'
        '• أحضر السجلات الطبية السابقة والأدوية الحالية.\n'
        '• ارتدِ ملابس مريحة لإجراء الفحوصات الروتينية.',

    'Physiotherapy': 'العلاج الطبيعي',
    'Recovery, mobility & rehabilitation': 'التعافي والحركة وإعادة التأهيل',
    'Recovery, mobility & rehabilitation sessions tailored to restore movement and reduce pain.':
        'جلسات تعافي وحركة وإعادة تأهيل مصممة لاستعادة الحركة وتخفيف الألم.',
    'from 450 EGP ': 'من 450 ج.م',
    'from 450 EGP  · Rehab session': 'من 450 ج.م · جلسة تأهيل',
    '30–45 min': '30–45 دقيقة',
    '30–45 min session · Rehab Center, 1st Floor':
        'جلسة 30–45 دقيقة · مركز التأهيل، الدور الأول',
    'Grand Hospital · Rehab Center, 1st Floor':
        'مستشفى جراند · مركز التأهيل، الدور الأول',
    'Grand Hospital\nRehab Center · Floor 1':
        'مستشفى جراند\nمركز التأهيل · الدور الأول',
    '• Wear loose, comfortable clothes and supportive shoes.\n'
        '• Bring any X-ray, MRI, or orthopedic notes.\n'
        '• Arrive 10 minutes early for assessment.\n'
        '• Let your therapist know about any new pain.':
        '• ارتدِ ملابس فضفاضة ومريحة وحذاءً مناسباً.\n'
        '• أحضر أي أشعة سينية أو رنين مغناطيسي أو تقارير عظام.\n'
        '• احضر قبل الموعد بـ 10 دقائق للتقييم.\n'
        '• أبلغ أخصائي العلاج الطبيعي بأي ألم جديد.',
    'Your session plan is reviewed immediately after assessment.':
        'تُراجع خطة جلستك فور الانتهاء من التقييم.',

    'Vaccination': 'التطعيمات',
    'Routine & seasonal protection': 'الحماية الروتينية والموسمية',
    'Routine & seasonal protection vaccines administered safely by trained medical staff.':
        'لقاحات الحماية الروتينية والموسمية تُعطى بأمان بواسطة طاقم طبي مدرب.',
    'from 200 EGP ': 'من 200 ج.م',
    'from 200 EGP  · Immunization visit': 'من 200 ج.م · زيارة تطعيم',
    '15 min': '15 دقيقة',
    '15 min visit · Immunization Clinic, 1st Floor':
        'زيارة 15 دقيقة · عيادة التطعيمات، الدور الأول',
    'Grand Hospital · Immunization Clinic, 1st Floor':
        'مستشفى جراند · عيادة التطعيمات، الدور الأول',
    'Grand Hospital\nImmunization Clinic · Floor 1':
        'مستشفى جراند\nعيادة التطعيمات · الدور الأول',
    '• Bring your vaccination record or ID.\n'
        '• Inform staff of any allergies or past reactions.\n'
        '• Eat normally and stay hydrated before your visit.\n'
        '• Plan to stay for a brief observation after the shot.':
        '• أحضر سجل التطعيمات الخاص بك أو بطاقة الهوية.\n'
        '• أبلغ الطاقم الطبي بأي حساسية أو تفاعلات سابقة.\n'
        '• تناول طعامك بشكل طبيعي وحافظ على شرب الماء قبل الزيارة.\n'
        '• خطط للبقاء لفترة ملاحظة قصيرة بعد التطعيم.',
    'Your vaccination record is updated immediately after your visit.':
        'يُحدّث سجل التطعيمات الخاص بك فور انتهاء الزيارة.',
    'Could not load specialties': 'تعذر تحميل التخصصات الطبية',
    'Could not load doctors': 'تعذر تحميل قائمة الأطباء',
    'Could not load services': 'تعذر تحميل الخدمات الصحية',
    'Retry': 'إعادة المحاولة',
    'Booking could not be saved': 'تعذر حفظ الحجز',
    '10 years': '10 سنوات',
    '10–15 min sample collection · Main Lab, 1st Floor':
        '10–15 دقيقة لأخذ العينة · المعمل الرئيسي، الدور الأول',
    'Progress notes are updated after each session.':
        'يتم تحديث ملاحظات التقدم بعد كل جلسة.',
    'Vaccination certificate is updated immediately.':
        'يتم تحديث شهادة التطعيم فورياً.',
    'No results found': 'لا توجد نتائج مطابقة',
    'Specialties': 'التخصصات',
    'Doctors': 'الأطباء',
  };

  static const List<String> _fullWeekDaysEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _shortWeekDaysEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthsEn = [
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

  // تحويل الأرقام الإنجليزية (0-9 -> ٠-٩)
  static String _digitsAr(String s) {
    const en = '0123456789';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final b = StringBuffer();
    for (final c in s.split('')) {
      final i = en.indexOf(c);
      b.write(i == -1 ? c : ar[i]);
    }
    return b.toString();
  }

  // نسخة عامة: تحوّل أي أرقام في النص لو اللغة عربي
  static String digitsAr(String s, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    return useArabic ? _digitsAr(s) : s;
  }

  // لأي رقم بتعرضه مباشرة (تقييم، عدد مرضى، رقم حجز...)
  static String trNum(Object value, {bool? arabic}) =>
      digitsAr('$value', arabic: arabic);

  // تنظيف المسافات الزيادة (مع الحفاظ على \n)
  static String _norm(String s) => s.replaceAll(RegExp(r'[ \t]+'), ' ').trim();

  // نسخة من الخريطة مفاتيحها منظفة، فالمسافات الزيادة متأثرش على الترجمة
  static final Map<String, String> _arNormalized = {
    for (final e in _ar.entries) _norm(e.key): e.value.trim(),
  };

  // أجزاء النص اللي بتيجي بعد السعر
  static const Map<String, String> _priceSuffix = {
    'consultation': 'استشارة',
    'In-person consultation': 'استشارة حضورية',
    'Diagnostic scan': 'فحص تشخيصي',
    'Lab analysis': 'تحاليل معملية',
    'Full checkup': 'فحص شامل',
    'Rehab session': 'جلسة تأهيل',
    'Immunization visit': 'زيارة تطعيم',
    'Sample collection': 'أخذ العينة',
    'Immunization': 'تطعيم',
  };

  // بتترجم صيغ الأسعار المختلفة زي: 300 EGP أو from 400 EGP أو 300 EGP / consultation
  static String? _trPrice(String text) {
    final m = RegExp(
      r'^(from\s+)?(\d[\d,.]*)\s*EGP\s*(?:([·/])\s*)?(.*)$',
    ).firstMatch(_norm(text));
    if (m == null) return null;

    final from = m.group(1) != null ? 'من ' : '';
    final price = '$from${m.group(2)} ج.م';
    final sep = m.group(3);
    final rest = m.group(4)!.trim();

    if (rest.isEmpty) return price;
    final restAr = _arNormalized[rest] ?? _priceSuffix[rest] ?? rest;

    // "300 EGP consultation" -> "استشارة 300 ج.م"
    if (sep == null) return '$restAr $price';
    return '$price $sep $restAr';
  }

  // الدالة الرئيسية لترجمة أي نص لو اللغة عربي وتحويل الأرقام جواه
  static String tr(String text, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (!useArabic) return text;
    return _digitsAr(
      _ar[text] ?? _arNormalized[_norm(text)] ?? _trPrice(text) ?? text,
    );
  }

  // بتجهز رسالة الترحيب باسم المستخدم في الصفحة الرئيسية
  static String trWelcome(String userName, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (userName.isEmpty) {
      return useArabic ? 'مرحباً' : 'Welcome';
    }
    return useArabic ? 'مرحباً $userName' : 'Welcome $userName';
  }

  // بتعرض عدد المواعيد المحجوزة بصيغة المفرد والمثنى والجمع في العربي
  static String trBookedCount(int count, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (!useArabic) {
      return 'You have $count booked appointments';
    }
    if (count == 0) return 'لا توجد مواعيد محجوزة';
    if (count == 1) return 'لديك موعد واحد محجوز';
    if (count == 2) return 'لديك موعدان محجوزان';
    if (count >= 3 && count <= 10) {
      return 'لديك ${_digitsAr('$count')} مواعيد محجوزة';
    }
    return 'لديك ${_digitsAr('$count')} موعداً محجوزاً';
  }

  // الفنكشن دي بتحول الوقت لصيغة عربي مع ص/م لو اللغة عربي
  static String trTime(String time, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (!useArabic) return time;
    return _digitsAr(time.replaceAll(' AM', ' ص').replaceAll(' PM', ' م'));
  }

  // الفنكشن دي بترجم التاريخ وتحول أرقامه للعربي
  static String trDate(String englishDate, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (!useArabic) return englishDate;

    // تنسيق متوقع: "Monday, November 2, 2026"
    final match = RegExp(
      r'^([A-Za-z]+),\s+([A-Za-z]+)\s+(\d+),\s+(\d+)$',
    ).firstMatch(englishDate.trim());
    if (match != null) {
      final day = tr(match.group(1)!, arabic: true);
      final month = tr(match.group(2)!, arabic: true);
      final dayNum = match.group(3)!;
      final year = match.group(4)!;
      return '$day، ${_digitsAr(dayNum)} $month ${_digitsAr(year)}';
    }

    // أي صيغة تانية (مثل "Nov 2, 2026" أو "2026-11-02" أو "02/11/2026"):
    // نترجم أسماء الأيام والشهور (كاملة أو مختصرة) ونحوّل الأرقام
    final out = englishDate.replaceAllMapped(RegExp(r'[A-Za-z]+'), (m) {
      final w = m.group(0)!;
      final i = _monthsEn.indexWhere((x) => x == w || x.substring(0, 3) == w);
      if (i != -1) return tr(_monthsEn[i], arabic: true);
      return tr(w, arabic: true);
    });
    return _digitsAr(out);
  }

  // بترجع اسم الشهر والسنة مترجمين
  static String trMonthYear(DateTime date, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    final monthName = _monthsEn[date.month - 1];
    final year = useArabic ? _digitsAr('${date.year}') : '${date.year}';
    return '${tr(monthName, arabic: useArabic)} $year';
  }

  // بتجهز عنوان اليوم المختار في شاشة حجز المواعيد
  static String trSelectedDayHeader(DateTime date, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    final dayName = _fullWeekDaysEn[date.weekday - 1];
    final monthName = _monthsEn[date.month - 1];
    if (!useArabic) {
      return '$dayName, $monthName ${date.day} · Local hospital time';
    }
    return '${tr(dayName, arabic: true)}، ${_digitsAr('${date.day}')} ${tr(monthName, arabic: true)} · بتوقيت المستشفى المحلي';
  }

  // بتجهز ملخص الزيارة المختارة (اليوم والوقت)
  static String trSelectedVisitSummary(
    DateTime date,
    String time, {
    bool? arabic,
  }) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    final shortDay = _shortWeekDaysEn[date.weekday - 1];
    final monthName = _monthsEn[date.month - 1];
    if (!useArabic) {
      return '$shortDay, ${monthName.substring(0, 3)} ${date.day}, ${date.year} · $time';
    }
    return '${tr(shortDay, arabic: true)}، ${_digitsAr('${date.day}')} ${tr(monthName, arabic: true)} ${_digitsAr('${date.year}')} · ${trTime(time, arabic: true)}';
  }

  // بتجهز رسالة خطأ تسجيل الدخول مترجمة حسب اللغة
  static String trLoginError(Object error, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    return useArabic
        ? _digitsAr('حدث خطأ أثناء تسجيل الدخول: $error')
        : 'An error occurred during login: $error';
  }

  // بتجهز رسالة خطأ إنشاء الحساب مترجمة حسب اللغة
  static String trCreateAccountError(Object error, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    return useArabic
        ? _digitsAr('حدث خطأ أثناء إنشاء الحساب: $error')
        : 'An error occurred while creating the account: $error';
  }

  // بتجهز نص إشعار تأكيد الحجز مع الدكتور
  static String trBookedWithDoctor(String doctorName, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (useArabic) {
      return 'تم الحجز بنجاح مع ${tr(doctorName, arabic: true)}';
    }
    return 'Booked successfully with $doctorName';
  }

  // بتجهز نص إشعار تأكيد حجز الخدمة الطبية
  static String trBookedService(String serviceName, {bool? arabic}) {
    final useArabic = arabic ?? localeNotifier.isArabic;
    if (useArabic) {
      return 'تم حجز خدمة ${tr(serviceName, arabic: true)} بنجاح';
    }
    return 'Booked $serviceName successfully';
  }
}

// اختصارات على BuildContext لتسهيل استدعاء الترجمة والأيقونات حسب اتجاه اللغة
extension AppLocalizationsContext on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  String tr(String text) => AppLocalizations.tr(text, arabic: isArabic);

  String trNum(Object value) => AppLocalizations.trNum(value, arabic: isArabic);

  String digitsAr(String text) =>
      AppLocalizations.digitsAr(text, arabic: isArabic);

  String trWelcome(String userName) =>
      AppLocalizations.trWelcome(userName, arabic: isArabic);

  String trBookedCount(int count) =>
      AppLocalizations.trBookedCount(count, arabic: isArabic);

  String trTime(String time) => AppLocalizations.trTime(time, arabic: isArabic);

  String trDate(String englishDate) =>
      AppLocalizations.trDate(englishDate, arabic: isArabic);

  String trMonthYear(DateTime date) =>
      AppLocalizations.trMonthYear(date, arabic: isArabic);

  String trSelectedDayHeader(DateTime date) =>
      AppLocalizations.trSelectedDayHeader(date, arabic: isArabic);

  String trSelectedVisitSummary(DateTime date, String time) =>
      AppLocalizations.trSelectedVisitSummary(date, time, arabic: isArabic);

  String trLoginError(Object error) =>
      AppLocalizations.trLoginError(error, arabic: isArabic);

  String trCreateAccountError(Object error) =>
      AppLocalizations.trCreateAccountError(error, arabic: isArabic);

  String trBookedWithDoctor(String doctorName) =>
      AppLocalizations.trBookedWithDoctor(doctorName, arabic: isArabic);

  String trBookedService(String serviceName) =>
      AppLocalizations.trBookedService(serviceName, arabic: isArabic);

  IconData get backArrowIcon =>
      isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new;

  IconData get backChevronIcon =>
      isArabic ? Icons.chevron_right : Icons.chevron_left;

  IconData get forwardChevronIcon =>
      isArabic ? Icons.chevron_left : Icons.chevron_right;
}