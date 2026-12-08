import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/network/site_api.dart';
import '../../core/session/auth_state.dart';

final class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

final class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final AuthSession session = await SiteApi().authenticate(
        action: _register ? 'register' : 'login',
        email: _email.text.trim(),
        password: _password.text,
        name: _register ? _name.text.trim() : null,
        phone: _register ? _phone.text.trim() : null,
      );
      await AuthState.save(session.token);
      if (!mounted) {
        return;
      }
      showAppMessage(context, 'أهلاً ${session.user.name}');
      context.pop();
    } catch (error) {
      setState(() => _error = error.toString().split(':').last.trim());
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: Text(_register ? 'حساب جديد' : 'تسجيل الدخول')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x4),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _register ? 'أنشئ حسابك' : 'أهلاً بعودتك',
                  style: AppTypography.headline.copyWith(
                    fontSize: 22,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  _register
                      ? 'حساب واحد يتابع طلباتك وعروضك ويحفظ عناوينك.'
                      : 'سجل دخولك لمتابعة الطلبات والعروض والفواتير.',
                  style: AppTypography.body.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x5),
                if (_register) ...<Widget>[
                  AppTextField(
                    controller: _name,
                    label: 'الاسم',
                    hint: 'اسمك الكامل',
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  AppTextField(
                    controller: _phone,
                    label: 'الجوال',
                    hint: '05xxxxxxxx',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: AppSpacing.x3),
                ],
                AppTextField(
                  controller: _email,
                  label: 'البريد الإلكتروني',
                  hint: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: AppSpacing.x3),
                AppTextField(
                  controller: _password,
                  label: 'كلمة المرور',
                  hint: '٦ أحرف على الأقل',
                  obscureText: true,
                  textDirection: TextDirection.ltr,
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    _error!,
                    style: AppTypography.caption.copyWith(color: palette.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.x5),
                AppButton(
                  label: _register ? 'إنشاء الحساب' : 'دخول',
                  expand: true,
                  busy: _busy,
                  onPressed: _busy ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.x3),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() {
                      _register = !_register;
                      _error = null;
                    }),
                    child: Text(
                      _register
                          ? 'عندي حساب — سجل دخول'
                          : 'ما عندك حساب؟ سجل الآن',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
