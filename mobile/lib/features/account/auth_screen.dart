import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/network/google_auth.dart';
import '../../core/network/site_api.dart';
import '../../core/session/auth_state.dart';
import '../../core/utils/links.dart';
import '../forms/phone_field.dart';

enum _AuthTab { login, register }

final class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

final class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _companyName = TextEditingController();
  final TextEditingController _taxNumber = TextEditingController();
  PhoneInput? _phone;
  String? _companyType;
  _AuthTab _tab = _AuthTab.login;
  bool _busy = false;
  bool _googleBusy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _companyName.dispose();
    _taxNumber.dispose();
    super.dispose();
  }

  void _selectTab(_AuthTab tab) {
    if (tab == _tab) {
      return;
    }
    setState(() {
      _tab = tab;
      _error = null;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final AuthSession session = await SiteApi().authenticate(
        action: _tab == _AuthTab.register ? 'register' : 'login',
        email: _email.text.trim(),
        password: _password.text,
        name: _tab == _AuthTab.register ? _name.text.trim() : null,
        phone: _tab == _AuthTab.register ? _phone?.value : null,
        companyName: _tab == _AuthTab.register
            ? _companyName.text.trim()
            : null,
        companyType: _tab == _AuthTab.register ? _companyType : null,
        taxNumber: _tab == _AuthTab.register ? _taxNumber.text.trim() : null,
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

  Future<void> _continueWithGoogle() async {
    if (!GoogleAuth.isConfigured) {
      showAppMessage(context, 'الدخول عبر Google غير مفعّل بعد', error: true);
      return;
    }
    setState(() => _googleBusy = true);
    try {
      final String? idToken = await GoogleAuth.authenticate();
      if (idToken == null) {
        return;
      }
      final AuthSession session = await SiteApi().authenticateWithGoogle(
        idToken,
      );
      await AuthState.save(session.token);
      if (!mounted) {
        return;
      }
      showAppMessage(context, 'أهلاً ${session.user.name}');
      context.pop();
    } on Exception catch (error) {
      setState(() => _error = error.toString().split(':').last.trim());
    } finally {
      if (mounted) {
        setState(() => _googleBusy = false);
      }
    }
  }

  Future<void> _forgotPassword() =>
      Links.open('${AppConfig.siteBaseUrl}/forgot-password');

  Widget _tabs() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final List<(_AuthTab, String)> tabs = <(_AuthTab, String)>[
      (_AuthTab.login, 'تسجيل الدخول'),
      (_AuthTab.register, 'حساب جديد'),
    ];
    return Row(
      children: [
        for (final (value, label) in tabs)
          Expanded(
            child: InkWell(
              onTap: () => _selectTab(value),
              child: Column(
                children: <Widget>[
                  Text(
                    label,
                    style: AppTypography.label.copyWith(
                      color: value == _tab
                          ? palette.textPrimary
                          : palette.textSecondary,
                      fontWeight: value == _tab
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  Container(
                    height: 2,
                    color: value == _tab
                        ? palette.textPrimary
                        : Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _errorBox() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final String? message = _error;
    if (message == null || message.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.x4),
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: palette.errorContainer,
        border: BorderDirectional(
          start: BorderSide(color: palette.error, width: 2),
          top: BorderSide(color: palette.border),
          end: BorderSide(color: palette.border),
          bottom: BorderSide(color: palette.border),
        ),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Text(
        message,
        style: AppTypography.body.copyWith(color: palette.error),
      ),
    );
  }

  Widget _orDivider() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      children: <Widget>[
        Expanded(child: Container(height: 1, color: palette.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3),
          child: Text(
            'أو',
            style: AppTypography.caption.copyWith(color: palette.textDisabled),
          ),
        ),
        Expanded(child: Container(height: 1, color: palette.border)),
      ],
    );
  }

  Widget _loginForm() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['current-password'],
        ),
        const SizedBox(height: AppSpacing.x2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _forgotPassword,
            style: TextButton.styleFrom(
              foregroundColor: palette.primary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x1),
            ),
            child: Text(
              'نسيت كلمة المرور؟',
              style: AppTypography.caption.copyWith(
                decoration: TextDecoration.underline,
                fontSize: 13,
              ),
            ),
          ),
        ),
        _errorBox(),
        AppButton(
          label: 'دخول',
          expand: true,
          size: AppButtonSize.large,
          busy: _busy,
          onPressed: _busy || _googleBusy ? null : _submit,
        ),
        const SizedBox(height: AppSpacing.x4),
        _orDivider(),
        const SizedBox(height: AppSpacing.x4),
        AppButton(
          label: 'المتابعة بـ Google',
          variant: AppButtonVariant.outline,
          expand: true,
          size: AppButtonSize.large,
          busy: _googleBusy,
          onPressed: _busy || _googleBusy ? null : _continueWithGoogle,
        ),
      ],
    );
  }

  Widget _registerForm() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          controller: _name,
          label: 'الاسم',
          autofillHints: const <String>['name'],
        ),
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x4),
        PhoneField(
          label: 'رقم الجوال (اختياري)',
          onChanged: (PhoneInput input) => setState(() => _phone = input),
        ),
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          help: '6 أحرف على الأقل',
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['new-password'],
        ),
        const SizedBox(height: AppSpacing.x5),
        Container(
          padding: const EdgeInsets.only(top: AppSpacing.x4),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: RahtkColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    const TextSpan(
                      text: 'حساب منشأة للجملة ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text: '(اختياري)',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                  ],
                ),
                style: AppTypography.body.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppTextField(
                controller: _companyName,
                label: 'اسم المنشأة',
                hint: 'مدرسة، فندق، شركة...',
              ),
              const SizedBox(height: AppSpacing.x4),
              AppSelect<String>(
                label: 'نوع المنشأة',
                value: _companyType,
                hint: 'اختر',
                onChanged: (String? value) =>
                    setState(() => _companyType = value),
                items: placeLabels.entries
                    .where(
                      (MapEntry<String, String> entry) => entry.key != 'home',
                    )
                    .map(
                      (MapEntry<String, String> entry) =>
                          DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppTextField(
                controller: _taxNumber,
                label: 'الرقم الضريبي',
                help: '15 رقماً — يظهر في الفاتورة',
                keyboardType: TextInputType.number,
                onChanged: (String value) => setState(
                  () => _taxNumber.text = value
                      .replaceAll(RegExp(r'\D'), '')
                      .substring(0, 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        _errorBox(),
        AppButton(
          label: 'إنشاء الحساب',
          expand: true,
          size: AppButtonSize.large,
          busy: _busy,
          onPressed: _busy || _googleBusy ? null : _submit,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
        children: <Widget>[
          _tabs(),
          const SizedBox(height: AppSpacing.x5),
          if (_tab == _AuthTab.login) _loginForm() else _registerForm(),
        ],
      ),
    );
  }
}
