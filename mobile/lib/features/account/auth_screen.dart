import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  static final List<TextInputFormatter> _taxFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(15),
  ];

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
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _phoneError;
  String? _taxError;
  String? _companyError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _companyName.dispose();
    _taxNumber.dispose();
    super.dispose();
  }

  void _clearFieldErrors() {
    _nameError = null;
    _emailError = null;
    _passwordError = null;
    _phoneError = null;
    _taxError = null;
    _companyError = null;
  }

  void _selectTab(_AuthTab tab) {
    if (tab == _tab) {
      return;
    }
    setState(() {
      _tab = tab;
      _error = null;
      _clearFieldErrors();
    });
  }

  bool _validate() {
    _clearFieldErrors();
    bool valid = true;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      _emailError = 'أدخل بريداً إلكترونياً صحيحاً';
      valid = false;
    }
    if (_password.text.length < 6) {
      _passwordError = 'كلمة المرور 6 أحرف على الأقل';
      valid = false;
    }
    if (_tab == _AuthTab.register) {
      if (_name.text.trim().length < 3) {
        _nameError = 'الاسم 3 أحرف على الأقل';
        valid = false;
      }
      final String phone = _phone?.value ?? '';
      if (phone.isNotEmpty &&
          !RegExp(r'^(05\d{8}|\+\d{7,15})$').hasMatch(phone)) {
        _phoneError = 'أدخل رقم جوال صحيحاً';
        valid = false;
      }
      final String tax = _taxNumber.text.trim();
      if (tax.isNotEmpty && !RegExp(r'^\d{15}$').hasMatch(tax)) {
        _taxError = 'الرقم الضريبي 15 رقماً';
        valid = false;
      }
      if (_companyName.text.trim().isNotEmpty && _companyType == null) {
        _companyError = 'اختر نوع المنشأة';
        valid = false;
      }
    }
    return valid;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      setState(() {});
      return;
    }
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

  Widget _header(RahtkPalette palette) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[palette.primary, palette.primaryDeep],
        ),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'مرحباً بك في راحتك',
                  style: AppTypography.headline.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'سجّل دخولك أو أنشئ حساباً لتتابع طلباتك وعروض الأسعار بسهولة.',
                  style: AppTypography.body.copyWith(
                    color: palette.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Image.asset(
            'assets/brand/logo.png',
            width: 64,
            height: 64,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _tabs(RahtkPalette palette) {
    final List<(_AuthTab, String)> tabs = <(_AuthTab, String)>[
      (_AuthTab.login, 'تسجيل الدخول'),
      (_AuthTab.register, 'حساب جديد'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          for (final (value, label) in tabs)
            Expanded(
              child: InkWell(
                onTap: () => _selectTab(value),
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
                  child: Column(
                    children: <Widget>[
                      Text(
                        label,
                        style: AppTypography.body.copyWith(
                          color: value == _tab
                              ? palette.primary
                              : palette.textSecondary,
                          fontWeight: value == _tab
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x2),
                      Container(
                        height: 2,
                        color: value == _tab
                            ? palette.primary
                            : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _errorBox(RahtkPalette palette) {
    final String? message = _error;
    if (message == null || message.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.x4),
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: palette.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: palette.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, size: 18, color: palette.error),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Text(
              message,
              style: AppTypography.body.copyWith(color: palette.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orDivider(RahtkPalette palette) {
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

  Widget _loginForm(RahtkPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          error: _emailError,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x5),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          error: _passwordError,
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['current-password'],
        ),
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
              style: AppTypography.caption.copyWith(fontSize: 13),
            ),
          ),
        ),
        _errorBox(palette),
        AppButton(
          label: 'دخول',
          busyLabel: 'جاري الدخول...',
          expand: true,
          size: AppButtonSize.large,
          busy: _busy,
          onPressed: _busy || _googleBusy ? null : _submit,
        ),
        const SizedBox(height: AppSpacing.x5),
        _orDivider(palette),
        const SizedBox(height: AppSpacing.x5),
        AppButton(
          label: 'المتابعة بـ Google',
          busyLabel: 'جاري الدخول...',
          variant: AppButtonVariant.outline,
          icon: Icons.g_mobiledata,
          expand: true,
          size: AppButtonSize.large,
          busy: _googleBusy,
          onPressed: _busy || _googleBusy ? null : _continueWithGoogle,
        ),
      ],
    );
  }

  Widget _companyFields(RahtkPalette palette) {
    final Widget name = AppTextField(
      controller: _companyName,
      label: 'اسم المنشأة',
      hint: 'مدرسة، فندق، شركة...',
    );
    final Widget type = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSelect<String>(
          label: 'نوع المنشأة',
          value: _companyType,
          hint: 'اختر',
          onChanged: (String? value) => setState(() => _companyType = value),
          items: placeLabels.entries
              .where((MapEntry<String, String> entry) => entry.key != 'home')
              .map(
                (MapEntry<String, String> entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              )
              .toList(growable: false),
        ),
        if (_companyError != null) ...<Widget>[
          const SizedBox(height: AppSpacing.x2),
          Text(
            _companyError!,
            style: AppTypography.micro.copyWith(color: palette.error),
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 420) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              name,
              const SizedBox(height: AppSpacing.x4),
              type,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: name),
            const SizedBox(width: AppSpacing.x3),
            Expanded(child: type),
          ],
        );
      },
    );
  }

  Widget _registerForm(RahtkPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          controller: _name,
          label: 'الاسم',
          error: _nameError,
          autofillHints: const <String>['name'],
        ),
        const SizedBox(height: AppSpacing.x5),
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          error: _emailError,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x5),
        PhoneField(
          label: 'رقم الجوال (اختياري)',
          onChanged: (PhoneInput input) => setState(() => _phone = input),
        ),
        if (_phoneError != null) ...<Widget>[
          const SizedBox(height: AppSpacing.x2),
          Text(
            _phoneError!,
            style: AppTypography.micro.copyWith(color: palette.error),
          ),
        ],
        const SizedBox(height: AppSpacing.x5),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          help: '6 أحرف على الأقل',
          error: _passwordError,
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['new-password'],
        ),
        const SizedBox(height: AppSpacing.x5),
        Container(
          padding: const EdgeInsets.only(top: AppSpacing.x5),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.border)),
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
              const SizedBox(height: AppSpacing.x5),
              _companyFields(palette),
              const SizedBox(height: AppSpacing.x5),
              AppTextField(
                controller: _taxNumber,
                label: 'الرقم الضريبي',
                help: '15 رقماً — يظهر في الفاتورة',
                error: _taxError,
                keyboardType: TextInputType.number,
                inputFormatters: _taxFormatters,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x5),
        _errorBox(palette),
        AppButton(
          label: 'إنشاء الحساب',
          busyLabel: 'جاري التسجيل...',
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
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      backgroundColor: palette.surfaceSunken,
      body: ListView(
        padding:
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.x4,
              vertical: AppSpacing.x6,
            ) +
            bottomInset(context),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                elevation: 2,
                color: palette.surfaceRaised,
                surfaceTintColor: Colors.transparent,
                shadowColor: palette.overlay,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.x6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _header(palette),
                      const SizedBox(height: AppSpacing.x6),
                      _tabs(palette),
                      const SizedBox(height: AppSpacing.x6),
                      if (_tab == _AuthTab.login)
                        _loginForm(palette)
                      else
                        _registerForm(palette),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
