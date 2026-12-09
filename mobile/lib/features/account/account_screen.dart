import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
            title: const Text('حسابي'),
            actions: <Widget>[
              if (loggedIn)
                IconButton(
                  onPressed: () => context.push(AppRoutes.chat),
                  icon: const Icon(Icons.forum_outlined),
                  tooltip: 'الدردشة',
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
        return RefreshIndicator(
          color: palette.primary,
          onRefresh: () async {
            setState(() => _future = SiteApi().fetchAccount());
            await _future;
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              AppCard(
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: palette.primaryContainer,
                      child: Text(
                        data.user.name.isEmpty
                            ? 'ر'
                            : data.user.name.substring(0, 1),
                        style: AppTypography.title.copyWith(
                          color: palette.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            data.user.name,
                            style: AppTypography.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            data.user.email,
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          if (data.user.phone != null &&
                              data.user.phone!.isNotEmpty)
                            Text(
                              data.user.phone!,
                              style: AppTypography.caption.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    AppBadge('${data.points} نقطة', icon: Icons.stars_outlined),
                  ],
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
