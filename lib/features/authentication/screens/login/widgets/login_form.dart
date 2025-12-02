import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/features/authentication/screens/signup/signup.dart';
import 'package:flutter_application_1/features/authentication/services/auth_service.dart';
import 'package:flutter_application_1/utils/constants/sizes.dart';
import 'package:flutter_application_1/utils/constants/text_strings.dart';
import 'package:flutter_application_1/common/widgets/login_signup/form_divider.dart';
import 'package:flutter_application_1/features/shop/screens/home/home.dart';

class TLoginForm extends StatelessWidget {
  TLoginForm({super.key});

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: TSizes.spaceBtwSections),

              /// Email
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Password
              TextFormField(
                controller: _passwordCtrl,
                decoration: const InputDecoration(labelText: 'Mật khẩu'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mật khẩu';
                  }
                  if (value.length < 6) {
                    return 'Mật khẩu phải có ít nhất 6 ký tự';
                  }
                  return null;
                },
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Login Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;

                    final email = _emailCtrl.text.trim();
                    final password = _passwordCtrl.text;

                    try {
                      final svc = AuthService();
                      await svc.login(email: email, password: password);

                      Get.snackbar(
                        'Thành công',
                        'Đăng nhập thành công',
                        snackPosition: SnackPosition.BOTTOM,
                      );

                      Get.offAll(() => const HomeScreen());
                    } catch (e) {
                      Get.snackbar(
                        'Đăng nhập thất bại',
                        e.toString(),
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                  child: const Text('Đăng nhập'),
                ),
              ),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Divider
              const TFormDivider(dividerText: "Hoặc"),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Social login (placeholder nếu bạn không có SocialButtons)
              const SizedBox.shrink(),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Create account
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Get.to(() => const SignupScreen()),
                  child: const Text(TTexts.createAccount),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
