import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grand_hospital_app/modules/app_localizations.dart';
import 'package:grand_hospital_app/modules/color.dart';
import '../home/home_screen.dart';

// الصفحة دي مسؤولة عن إنشاء حساب جديد للمريض
class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

// الكلاس ده مسؤول عن إدارة حالة صفحة إنشاء الحساب
class _CreateAccountState extends State<CreateAccount> {
  // متغيرات الحالة في الصفحة
  bool _isChecked = false;
  bool _isPasswordHidden = true;
  bool _isLoading = false;
  String? _selectedGender;
  DateTime? _selectedDate;

  // الكنترولرز بتاعة حقول الإدخال
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // متغيرات رسائل الخطأ لكل حقل
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _addressError;
  String? _passwordError;
  String? _dateError;
  String? _genderError;

  // بنقفل الكنترولرز لما الصفحة تتقفل عشان نحافظ على الذاكرة
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // الدالة دي بتفتح نافذة اختيار تاريخ الميلاد
  Future<void> _selectDate() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: context.tr('Select your date of birth'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme(
              brightness: isDark ? Brightness.dark : Brightness.light,
              primary: AppColors.primary,
              onPrimary: Colors.white,
              secondary: AppColors.primary,
              onSecondary: Colors.white,
              error: Colors.red,
              onError: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.darkText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _dateError = null;
      });
    }
  }

  // الدالة دي بتتأكد من صحة البيانات وبعدين تحفظها في Supabase
  Future<void> _validateAndSubmit() async {
    // هنا بنراجع كل الحقول ونتأكد إن مفيش بيانات ناقصة أو غلط
    setState(() {
      if (_nameController.text.trim().isEmpty) {
        _nameError = 'Please enter your full name.';
      } else {
        _nameError = null;
      }

      if (_phoneController.text.trim().isEmpty) {
        _phoneError = 'Please enter your phone number.';
      } else if (!RegExp(r'^01[0-9]{9}$')
          .hasMatch(_phoneController.text.trim())) {
        _phoneError =
            'Phone number must start with 01 and contain exactly 11 digits.';
      } else {
        _phoneError = null;
      }

      String emailInput = _emailController.text.trim();
      if (emailInput.isEmpty) {
        _emailError = 'Please enter your email.';
      } else if (!emailInput.endsWith('@gmail.com')) {
        _emailError = 'Email must end with @gmail.com';
      } else {
        _emailError = null;
      }

      if (_addressController.text.trim().isEmpty) {
        _addressError = 'Please enter your address.';
      } else {
        _addressError = null;
      }

      if (_selectedDate == null) {
        _dateError = 'Please select date.';
      } else {
        _dateError = null;
      }

      if (_selectedGender == null) {
        _genderError = 'Please select gender.';
      } else {
        _genderError = null;
      }

      if (_passwordController.text.length < 8) {
        _passwordError = 'Password must be at least 8 characters long.';
      } else {
        _passwordError = null;
      }
    });

    if (_nameError == null &&
        _phoneError == null &&
        _emailError == null &&
        _addressError == null &&
        _dateError == null &&
        _genderError == null &&
        _passwordError == null) {
      if (!_isChecked) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'Please agree to the Terms of Service and Privacy Policy.',
              ),
            ),
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final supabase = Supabase.instance.client;

        String formattedDate =
            '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

        // هنا بنحفظ بيانات المريض في Supabase وبنرجع الـ ID بتاعه
        final patientData = await supabase
            .from('patients')
            .insert({
              'full_name': _nameController.text.trim(),
              'phone': _phoneController.text.trim(),
              'email': _emailController.text.trim(),
              'address': _addressController.text.trim(),
              'date_of_birth': formattedDate,
              'gender': _selectedGender,
              'password_hash': _passwordController.text,
            })
            .select('patient_id')
            .single();

        // بناخد رقم المريض اللي رجع من قاعدة البيانات
        final int patientId = patientData['patient_id'];

        // هنا بنحفظ رقم المريض واسمه على الجهاز
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('patient_id', patientId);
        await prefs.setString('user_name', _nameController.text.trim());

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Account created successfully!')),
            backgroundColor: Colors.green,
          ),
        );

        // الجزء ده بينقل المستخدم للصفحة الرئيسية ويمسح الصفحات اللي قبلها
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomeScreen(userName: _nameController.text.trim()),
          ),
          (route) => false,
        );
      } catch (e) {
        // لو حصل خطأ بنعرض رسالة للمستخدم
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.trCreateAccountError(e)),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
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
        automaticallyImplyLeading: false,
        title: Text(
          context.tr('Create Account'),
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),

      // --- محتوى الصفحة ---
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- العنوان الترحيبي ---
              Text(
                context.tr('Your care, your account'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('Tell us a little about yourself to get started.'),
                style: TextStyle(fontSize: 14, color: AppColors.greyText),
              ),
              const SizedBox(height: 20),

              // --- حقل الاسم بالكامل ---
              _buildTextFieldLabel(context.tr('Full name')),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _nameController,
                hintText: context.tr('Enter the name'),
                errorText: _nameError,
                fieldType: 'name',
              ),
              if (_nameError != null) ...[
                const SizedBox(height: 4),
                Text(
                  context.tr(_nameError!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // --- حقل رقم الهاتف ---
              _buildTextFieldLabel(context.tr('Phone number')),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _phoneController,
                hintText: '01XXXXXXXXX',
                errorText: _phoneError,
                keyboardType: TextInputType.phone,
                fieldType: 'phone',
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
              ),
              if (_phoneError != null) ...[
                const SizedBox(height: 4),
                Text(
                  context.tr(_phoneError!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // --- حقل البريد الإلكتروني ---
              _buildTextFieldLabel(context.tr('Email')),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _emailController,
                hintText: context.tr('Enter your email'),
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                fieldType: 'email',
              ),
              if (_emailError != null) ...[
                const SizedBox(height: 4),
                Text(
                  context.tr(_emailError!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // --- حقل العنوان ---
              _buildTextFieldLabel(context.tr('Address')),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _addressController,
                hintText: context.tr('Enter the address'),
                errorText: _addressError,
                fieldType: 'address',
              ),
              if (_addressError != null) ...[
                const SizedBox(height: 4),
                Text(
                  context.tr(_addressError!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // --- تاريخ الميلاد والنوع ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextFieldLabel(context.tr('Date of birth')),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: _selectDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.searchBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: _dateError != null
                                  ? Border.all(color: Colors.red, width: 1.5)
                                  : Border.all(color: Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _selectedDate == null
                                        ? context.tr('Select date')
                                        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                                    style: TextStyle(
                                      color: _selectedDate == null
                                          ? AppColors.greyText
                                          : AppColors.darkText,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.greyText,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_dateError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            context.tr(_dateError!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextFieldLabel(context.tr('Gender')),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.searchBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: _genderError != null
                                ? Border.all(color: Colors.red, width: 1.5)
                                : Border.all(color: Colors.transparent),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedGender,
                              hint: Text(
                                context.tr('Select'),
                                style: TextStyle(
                                  color: AppColors.greyText,
                                  fontSize: 12,
                                ),
                              ),
                              isExpanded: true,
                              dropdownColor: AppColors.surface,
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.greyText,
                              ),
                              items: ['Male', 'Female'].map((gender) {
                                return DropdownMenuItem<String>(
                                  value: gender,
                                  child: Text(
                                    context.tr(gender),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                  _genderError = null;
                                });
                              },
                            ),
                          ),
                        ),
                        if (_genderError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            context.tr(_genderError!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- حقل كلمة المرور ---
              _buildTextFieldLabel(context.tr('Password')),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                style: TextStyle(color: AppColors.darkText),
                obscureText: _isPasswordHidden,
                onChanged: (value) {
                  if (value.length >= 8) {
                    setState(() {
                      _passwordError = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: '••••••••••••',
                  hintStyle: TextStyle(
                    color: AppColors.greyText,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppColors.searchBackground,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isPasswordHidden = !_isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      _isPasswordHidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.greyText,
                      size: 20,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: _passwordError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: _passwordError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : BorderSide.none,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: _passwordError != null
                        ? const BorderSide(color: Colors.red, width: 1.5)
                        : BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (_passwordError != null)
                Text(
                  context.tr(_passwordError!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                Text(
                  context.tr(
                    'Use 8+ characters, including a number and a symbol.',
                  ),
                  style: TextStyle(fontSize: 12, color: AppColors.greyText),
                ),
              const SizedBox(height: 12),

              // --- الموافقة على الشروط والأحكام ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _isChecked,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          _isChecked = val ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr(
                        'I agree to the Terms of Service and Privacy Policy, and consent to the use of my information for care.',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyText,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- زر إنشاء الحساب ---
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
                  onPressed: _isLoading ? null : _validateAndSubmit,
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
                          context.tr('Create Account'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // الدالة دي بتبني عنوان كل حقل إدخال
  Widget _buildTextFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
    );
  }

  // الدالة دي بتبني حقل الإدخال وتابع التحقق من البيانات جواه
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required String fieldType,
    String? errorText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(color: AppColors.darkText),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (value) {
        setState(() {
          if (fieldType == 'name') {
            if (value.trim().isNotEmpty) {
              _nameError = null;
            }
          } else if (fieldType == 'phone') {
            if (RegExp(r'^01[0-9]{9}$').hasMatch(value.trim())) {
              _phoneError = null;
            }
          } else if (fieldType == 'email') {
            if (value.trim().endsWith('@gmail.com')) {
              _emailError = null;
            }
          } else if (fieldType == 'address') {
            if (value.trim().isNotEmpty) {
              _addressError = null;
            }
          }
        });
      },
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: AppColors.greyText, fontSize: 14),
        filled: true,
        fillColor: AppColors.searchBackground,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: errorText != null
              ? const BorderSide(color: Colors.red, width: 1.5)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: errorText != null
              ? const BorderSide(color: Colors.red, width: 1.5)
              : BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: errorText != null
              ? const BorderSide(color: Colors.red, width: 1.5)
              : BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
