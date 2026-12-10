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

  Widget _backButton(RahtkPalette palette) {
    return IconButton(
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        }
      },
      tooltip: 'رجوع',
      icon: const Icon(Icons.arrow_forward),
      style: IconButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimaryContainer,
        minimumSize: const Size(40, 40),
        maximumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _hero(RahtkPalette palette) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.x4,
        MediaQuery.paddingOf(context).top + AppSpacing.x2,
        AppSpacing.x4,
        AppSpacing.x6,
      ),
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _backButton(palette),
              Expanded(
                child: Text(
                  'حسابي',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 18,
                    color: palette.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.x10),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          Image.asset(
            'assets/brand/logo.png',
            width: 96,
            height: 96,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'مرحباً بك في راحتك',
            textAlign: TextAlign.center,
            style: AppTypography.display.copyWith(
              color: palette.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'سجّل دخولك أو أنشئ حساباً لتتابع طلباتك وعروض الأسعار بسهولة.',
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: palette.successContainer),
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
      padding: const EdgeInsets.all(AppSpacing.x1),
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < tabs.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(width: AppSpacing.x1),
            Expanded(
              child: Material(
                color: tabs[index].$1 == _tab
                    ? palette.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: InkWell(
                  onTap: () => _selectTab(tabs[index].$1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.x2,
                    ),
                    child: Text(
                      tabs[index].$2,
                      textAlign: TextAlign.center,
                      style: AppTypography.label.copyWith(
                        color: tabs[index].$1 == _tab
                            ? palette.onPrimaryContainer
                            : palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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
            style: AppTypography.caption.copyWith(color: palette.textSecondary),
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
          prefixIcon: Icons.mail_outline,
          error: _emailError,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          hint: '••••••••',
          prefixIcon: Icons.lock_outline,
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
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'نسيت كلمة المرور؟',
              style: AppTypography.label.copyWith(fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x2),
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
          hint: 'الاسم الكامل أو اسم المنشأة',
          prefixIcon: Icons.person_outline,
          error: _nameError,
          autofillHints: const <String>['name'],
        ),
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          prefixIcon: Icons.mail_outline,
          error: _emailError,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['email'],
        ),
        const SizedBox(height: AppSpacing.x4),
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
        const SizedBox(height: AppSpacing.x4),
        AppTextField(
          controller: _password,
          label: 'كلمة المرور',
          hint: '••••••••',
          help: '6 أحرف على الأقل',
          prefixIcon: Icons.lock_outline,
          error: _passwordError,
          obscureText: true,
          textDirection: TextDirection.ltr,
          autofillHints: const <String>['new-password'],
        ),
        const SizedBox(height: AppSpacing.x5),
        Container(
          padding: const EdgeInsets.only(top: AppSpacing.x4),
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
              const SizedBox(height: AppSpacing.x4),
              _companyFields(palette),
              const SizedBox(height: AppSpacing.x4),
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

  Widget _formCard(RahtkPalette palette, Widget child) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x4),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: palette.borderStrong.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _tabs(palette),
          const SizedBox(height: AppSpacing.x6),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          _hero(palette),
          Padding(
            padding:
                const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x6,
                ) +
                bottomInset(context),
            child: _formCard(
              palette,
              _tab == _AuthTab.login
                  ? _loginForm(palette)
                  : _registerForm(palette),
            ),
          ),
        ],
      ),
    );
  }
}
