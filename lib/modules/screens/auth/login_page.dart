import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
// ignore: unused_import
import 'create_account.dart';
import '../home/home_screen.dart';

// الصفحة دي مسؤولة عن تسجيل دخول المريض
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة تسجيل الدخول
class _LoginPageState extends State<LoginPage> {
  // متغيرات الحالة في الصفحة
  bool isPasswordHidden = true;
  bool _isLoading = false;

  // الكنترولرز بتاعة الإيميل أو الموبايل وكلمة المرور
  final TextEditingController _emailOrPhoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // بنقفل الكنترولرز لما الصفحة تتقفل
  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // الدالة دي بتتصل بـ Supabase عشان تسجل دخول المريض
  Future<void> _login() async {
    final emailOrPhone = _emailOrPhoneController.text.trim();
    final password = _passwordController.text.trim();

    // بنتأكد إن المستخدم كتب البيانات قبل ما نكلم السيرفر
    if (emailOrPhone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Please enter your email or phone number and password.'),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      // هنا بنبحث عن المريض في Supabase بالإيميل أو الموبايل وكلمة المرور
      final response = await supabase
          .from('patients')
          .select()
          .or('email.eq.$emailOrPhone,phone.eq.$emailOrPhone')
          .eq('password_hash', password)
          .maybeSingle();

      if (!mounted) return;

      if (response == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Email/phone number or password is incorrect'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        final prefs = await SharedPreferences.getInstance();

        // هنا بنحفظ رقم المريض على الجهاز عشان نستخدمه في الحجوزات
        await prefs.setInt(
          'patient_id',
          (response['patient_id'] as num).toInt(),
        );

        // هنا بنحفظ اسم المريض على الجهاز
        await prefs.setString(
          'user_name',
          response['full_name']?.toString() ?? '',
        );

        // الجزء ده بينقل المستخدم للصفحة الرئيسية بعد نجاح تسجيل الدخول
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(userName: response['full_name']?.toString()),
          ),
        );
      }
    } catch (e) {
      // لو حصل خطأ في الاتصال بنعرض رسالة مناسبة
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.trLoginError(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
        title: Text(
          context.tr("Login"),
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),

      // --- محتوى الصفحة ---
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- الشعار والترحيب ---
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: const AssetImage('images/logo.png'),
                  backgroundColor: AppColors.surface,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  context.tr("Welcome"),
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  context.tr("Log in to keep your care connected."),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppColors.greyText),
                ),
              ),
              const SizedBox(height: 30),

              // --- حقل البريد الإلكتروني أو الهاتف ---
              Text(
                context.tr("Email or phoen"),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailOrPhoneController,
                style: TextStyle(color: AppColors.darkText),
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: context.tr("Email or phoen"),
                  hintStyle: TextStyle(color: AppColors.greyText),
                  suffixIcon: Icon(
                    Icons.email_outlined,
                    color: AppColors.greyText,
                  ),
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- حقل كلمة المرور ---
              Text(
                context.tr("Password"),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                style: TextStyle(color: AppColors.darkText),
                obscureText: isPasswordHidden,
                decoration: InputDecoration(
                  hintText: "••••••••••••",
                  hintStyle: TextStyle(color: AppColors.greyText),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.greyText,
                    ),
                  ),
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // --- زر استعادة كلمة المرور ---
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text(
                    context.tr("Forgot Password?"),
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // --- زر تسجيل الدخول ---
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          context.tr("Log In"),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 30),

              // --- قسم إنشاء حساب جديد ---
              Center(
                child: Text(
                  context.tr("New to Grand Hospital?"),
                  style: TextStyle(color: AppColors.greyText, fontSize: 13),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // الجزء ده بينقل المستخدم لصفحة إنشاء حساب جديد
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateAccount(),
                      ),
                    );
                  },
                  child: Text(
                    context.tr("Create Account"),
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 35),

              // --- رسالة الخصوصية ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 14, color: AppColors.greyText),
                  const SizedBox(width: 6),
                  Text(
                    context.tr("Your medical information stays private."),
                    style: TextStyle(color: AppColors.greyText, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}