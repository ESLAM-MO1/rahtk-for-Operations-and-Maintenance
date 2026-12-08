import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_router.dart';
import '../../core/session/session_store.dart';
import '../site/ui.dart';

final class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

final class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  bool register = false;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surfaceRaised,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    final Map<String, dynamic>? response = await SiteApi().authenticate(
      action: register ? 'register' : 'login',
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      name: register ? nameController.text.trim() : null,
      phone: register ? phoneController.text.trim() : null,
    );
    final Object? token = response?['token'];
    if (response != null && response['ok'] == true && token is String) {
      await SessionStore.save(token);
      if (mounted) {
        context.go(AppRoutes.account);
      }
      return;
    }
    if (mounted) {
      setState(() {
        busy = false;
        error = response?['message'] as String? ?? 'تعذر تسجيل الدخول';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      appBar: GFAppBar(
        backgroundColor: AppColors.primaryDeep,
        title: GFTypography(
          text: register ? 'إنشاء حساب' : 'تسجيل الدخول',
          type: GFTypographyType.typo5,
          showDivider: false,
          textColor: AppColors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        leading: GFIconButton(
          icon: const Icon(Icons.arrow_forward, color: AppColors.onPrimary),
          type: GFButtonType.transparent,
          onPressed: () => context.go(AppRoutes.more),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x4),
        children: <Widget>[
          rahtkCard(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const GFTypography(
                  text: 'حسابك في راحتك',
                  type: GFTypographyType.typo3,
                  showDivider: false,
                  textColor: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x2),
                const Text(
                  'تابع طلباتك وعروض الأسعار والرسائل من نفس حساب موقع راحتك.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                if (register) ...<Widget>[
                  GFTextField(
                    controller: nameController,
                    decoration: decoration('الاسم'),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: AppSpacing.x3),
                ],
                GFTextField(
                  controller: emailController,
                  decoration: decoration('البريد الإلكتروني'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.x3),
                if (register) ...<Widget>[
                  GFTextField(
                    controller: phoneController,
                    decoration: decoration('رقم الجوال'),
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: AppSpacing.x3),
                ],
                GFTextField(
                  controller: passwordController,
                  decoration: decoration('كلمة المرور'),
                  obscureText: true,
                ),
                if (error != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    error!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actions: <Widget>[
              rahtkButton(
                register ? 'إنشاء الحساب' : 'دخول',
                onPressed: busy ? null : submit,
                icon: Icons.login_outlined,
              ),
              GFButton(
                text: register ? 'عندي حساب' : 'حساب جديد',
                type: GFButtonType.outline,
                color: AppColors.primary,
                textColor: AppColors.primary,
                shape: GFButtonShape.pills,
                onPressed: () => setState(() => register = !register),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
