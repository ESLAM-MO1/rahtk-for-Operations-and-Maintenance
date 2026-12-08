import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_router.dart';
import '../../core/session/session_store.dart';
import '../site/app_shell.dart';
import '../site/data.dart';
import '../site/ui.dart';

final class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

final class _AccountScreenState extends State<AccountScreen> {
  Map<String, dynamic>? account;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (!SessionStore.isLoggedIn) {
      setState(() => loading = false);
      return;
    }
    final Map<String, dynamic>? response = await SiteApi().fetchAccount();
    if (mounted) {
      setState(() {
        account = response;
        loading = false;
      });
    }
  }

  Future<void> logout() async {
    await SessionStore.clear();
    if (mounted) {
      context.go(AppRoutes.more);
    }
  }

  Widget section(
    String title,
    List<Object?> items,
    String Function(Map<String, dynamic>) line,
  ) {
    final List<Map<String, dynamic>> rows = items
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
    return GFAccordion(
      title: '$title (${rows.length})',
      collapsedTitleBackgroundColor: AppColors.surfaceRaised,
      expandedTitleBackgroundColor: AppColors.primaryContainer,
      contentBackgroundColor: AppColors.surfaceRaised,
      collapsedIcon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.primary,
      ),
      expandedIcon: const Icon(
        Icons.keyboard_arrow_up,
        color: AppColors.primary,
      ),
      contentChild: rows.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.x4),
              child: Text(
                'لا توجد بيانات بعد',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final Map<String, dynamic> row in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.x2,
                    ),
                    child: Text(
                      line(row),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> data = account == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(account!);
    return SiteShell(
      tab: 3,
      title: 'حسابي',
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          if (!SessionStore.isLoggedIn)
            rahtkCard(
              content: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GFTypography(
                    text: 'سجل دخولك لمتابعة طلباتك',
                    type: GFTypographyType.typo4,
                    showDivider: false,
                    textColor: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: AppSpacing.x2),
                  Text(
                    'نفس حساب موقع راحتك، طلباتك وعروضك ورسائلك في مكان واحد.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  'تسجيل الدخول',
                  icon: Icons.login_outlined,
                  onPressed: () => context.push(AppRoutes.auth),
                ),
              ],
            )
          else if (loading)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.x8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (account == null || data['ok'] != true)
            rahtkCard(
              content: const Text(
                'تعذر تحميل الحساب. تحقق من الاتصال ثم أعد فتح الشاشة.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              actions: <Widget>[rahtkButton('إعادة المحاولة', onPressed: load)],
            )
          else ...<Widget>[
            rahtkCard(
              color: AppColors.primary,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GFTypography(
                    text:
                        'أهلاً ${(data['user'] as Map<String, dynamic>?)?['name'] ?? ''}',
                    type: GFTypographyType.typo3,
                    showDivider: false,
                    textColor: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    '${(data['user'] as Map<String, dynamic>?)?['email'] ?? ''}',
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  GFBadge(
                    text: 'نقاطك: ${data['points'] ?? 0}',
                    color: AppColors.gold,
                    textColor: AppColors.onAccent,
                    size: GFSize.SMALL,
                  ),
                ],
              ),
            ),
            rahtkCard(
              content: Column(
                children: <Widget>[
                  section(
                    'طلباتي',
                    data['orders'] as List<Object?>? ?? const <Object?>[],
                    (Map<String, dynamic> row) =>
                        '${row['number']} — ${row['status']} — ${row['total']} ر.س',
                  ),
                  section(
                    'عروض الأسعار',
                    data['quotes'] as List<Object?>? ?? const <Object?>[],
                    (Map<String, dynamic> row) =>
                        '${row['number']} — ${row['status']}',
                  ),
                  section(
                    'الاشتراكات',
                    data['subscriptions'] as List<Object?>? ??
                        const <Object?>[],
                    (Map<String, dynamic> row) =>
                        '${row['interval']} — ${row['status']}',
                  ),
                  section(
                    'الإشعارات',
                    data['notifications'] as List<Object?>? ??
                        const <Object?>[],
                    (Map<String, dynamic> row) =>
                        '${row['title']}: ${row['body']}',
                  ),
                ],
              ),
            ),
            rahtkCard(
              content: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GFTypography(
                    text: 'الإدارة',
                    type: GFTypographyType.typo4,
                    showDivider: false,
                    textColor: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: AppSpacing.x2),
                  Text(
                    'طلباتك وعروضك ورسائلك تظهر مباشرة في لوحة أدمن الموقع.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  'لوحة التحكم',
                  icon: Icons.admin_panel_settings_outlined,
                  type: GFButtonType.outline,
                  onPressed: () =>
                      launchUrl(Uri.parse('${SiteData.baseUrl}/admin')),
                ),
                rahtkButton(
                  'خروج',
                  icon: Icons.logout_outlined,
                  color: AppColors.error,
                  onPressed: logout,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
