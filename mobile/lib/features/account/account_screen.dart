import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/money/money.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_routes.dart';
import '../../core/session/auth_state.dart';

final class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

final class _AccountScreenState extends State<AccountScreen> {
  Future<AccountData>? _future;

  @override
  void initState() {
    super.initState();
    if (AuthState.loggedIn.value) {
      _future = SiteApi().fetchAccount();
    }
  }

  Future<void> _pickAvatar() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 900,
    );
    if (file == null) {
      return;
    }
    final List<int> bytes = await file.readAsBytes();
    if (bytes.length > 1500000) {
      if (mounted) {
        showAppMessage(
          context,
          'الصورة كبيرة جداً — اختر صورة أصغر',
          error: true,
        );
      }
      return;
    }
    final String ext = file.path.toLowerCase().endsWith('.png')
        ? 'png'
        : 'jpeg';
    final String dataUrl = 'data:image/$ext;base64,${base64Encode(bytes)}';
    try {
      await SiteApi().updateAvatar(dataUrl);
      if (!mounted) {
        return;
      }
      setState(() => _future = SiteApi().fetchAccount());
      await _future;
      if (mounted) {
        showAppMessage(context, 'تم تحديث صورة الملف الشخصي');
      }
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          error.toString().split(':').last.trim(),
          error: true,
        );
      }
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'الملف الشخصي',
                  style: AppTypography.title.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.photo_camera_outlined,
                    color: palette.primary,
                  ),
                  title: Text(
                    'تعديل الصورة والبيانات',
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'الصورة الشخصية تُعدَّل من حسابك على الموقع',
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickAvatar();
                  },
                ),
                Divider(color: palette.border, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.description_outlined,
                    color: palette.primary,
                  ),
                  title: Text(
                    'الملف التعريفي (PDF)',
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'نبذة عن راحتك وخدماتها وشهاداتها',
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.push(AppRoutes.profile);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    await AuthState.clear();
    if (mounted) {
      setState(() => _future = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<bool>(
      valueListenable: AuthState.loggedIn,
      builder: (BuildContext context, bool loggedIn, _) {
        return Scaffold(
          backgroundColor: palette.surfaceSunken,
          appBar: AppBar(
            centerTitle: true,
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.more),
              icon: const Icon(Icons.menu),
              tooltip: 'المزيد',
            ),
            title: Text(
              'الملف الشخصي',
              style: AppTypography.title.copyWith(color: palette.textPrimary),
            ),
            actions: <Widget>[
              IconButton(
                onPressed: () => context.push(AppRoutes.chat),
                icon: const Icon(Icons.forum_outlined),
                tooltip: 'الدردشة',
              ),
              IconButton(
                onPressed: () => context.go(AppRoutes.more),
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'الإعدادات',
              ),
            ],
          ),
          body: !loggedIn
              ? _Guest(onLogin: () => context.push(AppRoutes.auth))
              : _body(),
        );
      },
    );
  }

  Widget _body() {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final Future<AccountData>? future = _future;
    if (future == null) {
      return const LoadingView();
    }
    return FutureBuilder<AccountData>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<AccountData> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(label: 'نحمل بيانات حسابك');
        }
        if (snapshot.hasError) {
          return StateMessage(
            icon: Icons.cloud_off_outlined,
            title: 'تعذر تحميل الحساب',
            body: 'سجل الدخول مرة أخرى أو تحقق من الاتصال.',
            actionLabel: 'إعادة المحاولة',
            onAction: () => setState(() => _future = SiteApi().fetchAccount()),
          );
        }
        final AccountData data = snapshot.data!;
        final List<_SummaryCardData> summaries = <_SummaryCardData>[
          _SummaryCardData(
            icon: Icons.shopping_bag_outlined,
            title: 'طلباتي',
            description: '${data.orders.length} طلب • تابع حالتها مع الدعم',
            tint: palette.primaryContainer,
            route: AppRoutes.chat,
          ),
          _SummaryCardData(
            icon: Icons.request_quote_outlined,
            title: 'عروض الأسعار',
            description: '${data.quotes.length} عرض • اطلب عرضاً جديداً',
            tint: palette.successContainer,
            route: AppRoutes.quote,
          ),
          _SummaryCardData(
            icon: Icons.calendar_month_outlined,
            title: 'الاشتراكات',
            description: '${data.subscriptions.length} اشتراك • باقات راحتك',
            tint: palette.surfaceSunken,
            route: AppRoutes.packages,
          ),
          _SummaryCardData(
            icon: Icons.stars_outlined,
            title: 'النقاط',
            description: '${data.points} نقطة • برنامج المكافآت',
            tint: palette.gold.withValues(alpha: 0.14),
            route: AppRoutes.referral,
          ),
        ];
        return RefreshIndicator(
          color: palette.primary,
          onRefresh: () async {
            setState(() => _future = SiteApi().fetchAccount());
            await _future;
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              _ProfileHeader(
                name: data.user.name.isEmpty ? 'عميل راحتك' : data.user.name,
                email: data.user.email,
                phone: data.user.phone,
                avatarUrl: data.user.avatarUrl,
                onEdit: () => _editProfile(context),
              ),
              const SizedBox(height: AppSpacing.x2),
              _ChipGroup(
                title: 'نقاط القوة',
                labels: const <String>['النظافة', 'الصيانة', 'أسعار الجملة'],
                background: palette.successContainer,
                foreground: palette.success,
              ),
              const SizedBox(height: AppSpacing.x3),
              _ChipGroup(
                title: 'مجالات التحسين',
                labels: const <String>['المتابعة', 'الجدولة'],
                background: palette.errorContainer,
                foreground: palette.error,
              ),
              const SizedBox(height: AppSpacing.x2),
              const _LightTitle(title: 'ملخص حسابي'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: summaries.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.x3,
                    crossAxisSpacing: AppSpacing.x3,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (BuildContext context, int index) =>
                      _SummaryCard(data: summaries[index]),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              _Section(
                title: 'طلباتي',
                child: data.orders.isEmpty
                    ? _emptyLine('لا توجد طلبات بعد.')
                    : Column(
                        children: <Widget>[
                          for (final OrderSummary order in data.orders)
                            _OrderRow(order: order),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.x4),
              _Section(
                title: 'عروض الأسعار',
                child: data.quotes.isEmpty
                    ? _emptyLine('لا توجد طلبات عرض سعر.')
                    : Column(
                        children: <Widget>[
                          for (final QuoteSummary quote in data.quotes)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.x3,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          quote.number,
                                          style: AppTypography.label.copyWith(
                                            color: palette.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (quote.note.isNotEmpty)
                                          Text(
                                            quote.note,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.micro.copyWith(
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  AppBadge.outline(
                                    quoteStatusLabel(quote.status),
                                    color: palette.primary,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              if (data.subscriptions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.x4),
                _Section(
                  title: 'اشتراكاتي',
                  child: Column(
                    children: <Widget>[
                      for (final SubscriptionSummary item in data.subscriptions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.x2),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  '${item.interval == 'monthly' ? 'شهري' : item.interval} — ${Money.sar(item.price)}',
                                  style: AppTypography.caption.copyWith(
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              AppBadge.outline(
                                item.status,
                                color: palette.primary,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.x4),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    _MenuRow(
                      icon: Icons.forum_outlined,
                      label: 'دردشة الدعم',
                      onTap: () => context.push(AppRoutes.chat),
                    ),
                    _MenuRow(
                      icon: Icons.description_outlined,
                      label: 'الملف التعريفي',
                      onTap: () => context.push(AppRoutes.profile),
                    ),
                    _MenuRow(
                      icon: Icons.help_outline,
                      label: 'الأسئلة الشائعة',
                      onTap: () => context.push(AppRoutes.faq),
                    ),
                    _MenuRow(
                      icon: Icons.support_agent_outlined,
                      label: 'تواصل معنا',
                      onTap: () => context.push(AppRoutes.contact),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppButton(
                label: 'تسجيل الخروج',
                variant: AppButtonVariant.outline,
                expand: true,
                onPressed: _logout,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyLine(String text) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Text(
      text,
      style: AppTypography.caption.copyWith(color: palette.textSecondary),
    );
  }
}

ImageProvider<Object>? _avatarProvider(String? url) {
  if (url == null || url.isEmpty) {
    return null;
  }
  if (url.startsWith('data:image')) {
    final int comma = url.indexOf(',');
    if (comma < 0) {
      return null;
    }
    try {
      return MemoryImage(base64Decode(url.substring(comma + 1)));
    } on Exception {
      return null;
    }
  }
  if (url.startsWith('http')) {
    return NetworkImage(url);
  }
  return null;
}

final class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            right: -80,
            top: -96,
            child: Transform.rotate(
              angle: -0.6,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: palette.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(48),
                ),
              ),
            ),
          ),
          Positioned(
            left: -56,
            top: 24,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: palette.gold.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.x4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Stack(
                  alignment: Alignment.bottomLeft,
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.border),
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: palette.primary,
                        backgroundImage: _avatarProvider(avatarUrl),
                        child: _avatarProvider(avatarUrl) == null
                            ? Text(
                                name.isEmpty ? 'ر' : name.substring(0, 1),
                                style: AppTypography.display.copyWith(
                                  fontSize: 36,
                                  color: palette.onPrimary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Material(
                        color: palette.gold,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: onEdit,
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: palette.onAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.x4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'عميل راحتك',
                        style: AppTypography.body.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      if (email.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      if (phone != null && phone!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            phone!,
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.x2),
                      TextButton(
                        onPressed: onEdit,
                        style: TextButton.styleFrom(
                          foregroundColor: palette.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'تعديل الملف',
                          style: AppTypography.caption.copyWith(
                            color: palette.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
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

final class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.title,
    required this.labels,
    required this.background,
    required this.foreground,
  });

  final String title;
  final List<String> labels;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.label.copyWith(
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: <Widget>[
              for (final String label in labels)
                Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x3,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: AppTypography.caption.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _LightTitle extends StatelessWidget {
  const _LightTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.x4,
        AppSpacing.x2,
        AppSpacing.x4,
        AppSpacing.x3,
      ),
      child: Text(
        title,
        style: AppTypography.headline.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w300,
          color: palette.textPrimary,
        ),
      ),
    );
  }
}

final class _SummaryCardData {
  const _SummaryCardData({
    required this.icon,
    required this.title,
    required this.description,
    required this.tint,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color tint;
  final String route;
}

final class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});

  final _SummaryCardData data;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return SizedBox.expand(
      child: Material(
        color: data.tint,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: () => context.push(data.route),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: palette.border.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: palette.surface.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(AppRadius.control),
                      ),
                      child: Icon(data.icon, size: 16, color: palette.primary),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.bookmark_border,
                      size: 16,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.micro.copyWith(
                    fontSize: 10,
                    color: palette.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _Guest extends StatelessWidget {
  const _Guest({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
      children: <Widget>[
        AppPrimaryPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.account_circle_outlined,
                size: 40,
                color: palette.gold,
              ),
              const SizedBox(height: AppSpacing.x3),
              Text(
                'حسابك عند راحتك',
                style: AppTypography.headline.copyWith(
                  color: palette.onPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'تابع طلباتك، عروض الأسعار، الاشتراكات، ونقاطك — بكل سهولة من مكان واحد.',
                style: AppTypography.body.copyWith(
                  color: palette.onPrimary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: AppSpacing.x5),
              AppButton(
                label: 'تسجيل الدخول أو حساب جديد',
                variant: AppButtonVariant.gold,
                icon: Icons.login,
                onPressed: onLogin,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _MenuRow(
                icon: Icons.description_outlined,
                label: 'الملف التعريفي للشركة',
                onTap: () => context.push(AppRoutes.profile),
              ),
              _MenuRow(
                icon: Icons.help_outline,
                label: 'الأسئلة الشائعة',
                onTap: () => context.push(AppRoutes.faq),
              ),
              _MenuRow(
                icon: Icons.support_agent_outlined,
                label: 'تواصل معنا',
                onTap: () => context.push(AppRoutes.contact),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.title.copyWith(
              fontSize: 17,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          child,
        ],
      ),
    );
  }
}

final class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final String date =
        '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  order.number,
                  style: AppTypography.label.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$date • ${order.items.length} منتج • ${Money.sar(order.total)}',
                  style: AppTypography.micro.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppBadge.outline(
            orderStatusLabel(order.status),
            color: palette.primary,
          ),
        ],
      ),
    );
  }
}

final class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3 + 2,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: palette.primary),
            const SizedBox(width: AppSpacing.x3),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(color: palette.textPrimary),
              ),
            ),
            Icon(Icons.chevron_left, size: 18, color: palette.textDisabled),
          ],
        ),
      ),
    );
  }
}
