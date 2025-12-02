import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/features/authentication/screens/signup/verify_email.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/constants/text_strings.dart';
import 'package:flutter_application_1/features/authentication/controllers/auth_controller.dart';

class TSignupForm extends StatefulWidget {
  const TSignupForm({super.key});

  @override
  State<TSignupForm> createState() => _TSignupFormState();
}

class _TSignupFormState extends State<TSignupForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  bool _agreeTerms = false;
  bool _obscurePassword = true;

  // Use AuthController if registered; else create one locally
  AuthController get _authController {
    try {
      return Get.find<AuthController>();
    } catch (e) {
      // If not found, create one (optional)
      return Get.put(AuthController());
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _onSignUpPressed() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      Get.snackbar(
        'Lỗi',
        'Vui lòng đồng ý điều khoản',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final fullName = _fullNameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    try {
      // call controller -> controller calls AuthService.register(...)
      await _authController.register(fullName, email, password);

      // If register resolves without throwing, assume success
      Get.off(() => const VerifyEmailScreen());
    } catch (e) {
      // AuthController or AuthService should throw with meaningful message
      Get.snackbar(
        'Đăng ký thất bại',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Vui lòng nhập email';
    final regex = RegExp(r'^\S+@\S+\.\S+$');
    if (!regex.hasMatch(value.trim())) return 'Email không hợp lệ';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
    if (value.length < 6) return 'Mật khẩu phải ít nhất 6 ký tự';
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value != _passwordCtrl.text) return 'Mật khẩu xác nhận không khớp';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Full name
          TextFormField(
            controller: _fullNameCtrl,
            decoration: const InputDecoration(labelText: 'Họ và tên'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),

          // Email
          TextFormField(
            controller: _emailCtrl,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),

          // Password
          TextFormField(
            controller: _passwordCtrl,
            decoration: InputDecoration(
              labelText: 'Mật khẩu',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            obscureText: _obscurePassword,
            validator: _validatePassword,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),

          // Confirm password
          TextFormField(
            controller: _confirmCtrl,
            decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu'),
            obscureText: true,
            validator: _validateConfirm,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),

          // Terms checkbox (you already have a widget, integrate it or use our local boolean)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(
                value: _agreeTerms,
                onChanged: (v) => setState(() => _agreeTerms = v ?? false),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: TTexts.iAgreeTo),
                      TextSpan(text: ' '),
                      TextSpan(
                        text: TTexts.privacyPolicy,
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwSections),

          // Sign Up button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onSignUpPressed,
              child: const Text(TTexts.createAccount),
            ),
          ),
        ],
      ),
    );
  }
}
