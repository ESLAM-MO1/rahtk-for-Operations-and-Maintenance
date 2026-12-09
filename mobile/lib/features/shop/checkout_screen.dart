import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/money/money.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_routes.dart';
import '../../core/session/auth_state.dart';
import 'cart_store.dart';

final class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

final class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _address = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _busy = false;

  Future<void> _placeOrder() async {
    if (_address.text.trim().isEmpty) {
      showAppMessage(context, 'اكتب عنوان التوصيل', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final String number = await SiteApi().createOrder(
        lines: CartStore.lines
            .map((CartLine line) => line.toOrderLine())
            .toList(growable: false),
        address: _address.text.trim(),
        note: _note.text.trim(),
      );
      CartStore.clear();
      if (!mounted) {
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('تم استلام طلبك'),
          content: Text('رقم الطلب $number. بنتواصل معك لتأكيد التوصيل.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تمام'),
            ),
          ],
        ),
      );
      if (mounted) {
        context.go(AppRoutes.home);
      }
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          error.toString().split(':').last.trim(),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<bool>(
      valueListenable: AuthState.loggedIn,
      builder: (BuildContext context, bool loggedIn, _) {
        return Scaffold(
          backgroundColor: palette.surface,
          appBar: AppBar(title: const Text('إتمام الطلب')),
          body: !loggedIn
              ? StateMessage(
                  icon: Icons.lock_outline,
                  title: 'سجل الدخول لإتمام الطلب',
                  body:
                      'نحفظ طلباتك وعناوينك في حسابك، وتقدر تتابع حالة التوصيل.',
                  actionLabel: 'تسجيل الدخول',
                  onAction: () => context.push(AppRoutes.auth),
                )
              : CartStore.lines.isEmpty
              ? StateMessage(
                  icon: Icons.shopping_bag_outlined,
                  title: 'سلتك فاضية',
                  body: 'أضف منتجات أولاً ثم أكمل الطلب.',
                  actionLabel: 'تصفح المتجر',
                  onAction: () => context.go(AppRoutes.shop),
                )
              : ListView(
                  padding:
                      const EdgeInsets.all(AppSpacing.x4) +
                      bottomInset(context),
                  children: <Widget>[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'عنوان التوصيل',
                            style: AppTypography.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          AppTextField(
                            controller: _address,
                            label: 'العنوان',
                            hint: 'الحي، الشارع، رقم المبنى',
                            maxLines: 2,
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          AppTextField(
                            controller: _note,
                            label: 'ملاحظات الطلب',
                            hint: 'وقت التوصيل المناسب أو أي تفاصيل (اختياري)',
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'طريقة الدفع',
                            style: AppTypography.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.payments_outlined,
                                size: 18,
                                color: palette.primary,
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Text(
                                  'الدفع عند الاستلام — نقداً أو شبكة',
                                  style: AppTypography.body.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppBand(
                      child: Column(
                        children: <Widget>[
                          for (final CartLine line in CartStore.lines)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.x2,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      '${line.nameAr} × ${line.qty}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    Money.sar(line.total),
                                    style: AppTypography.caption.copyWith(
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Divider(color: palette.border, height: 1),
                          const SizedBox(height: AppSpacing.x3),
                          Row(
                            children: <Widget>[
                              Text(
                                'الإجمالي',
                                style: AppTypography.label.copyWith(
                                  color: palette.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                Money.sar(CartStore.subtotal),
                                style: AppTypography.title.copyWith(
                                  color: palette.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'شامل ضريبة القيمة المضافة',
                              style: AppTypography.micro.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    Text(
                      'بإرسال الطلب أنت توافق على سياسة الاستبدال والاسترجاع الخاصة براحتك.',
                      style: AppTypography.micro.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppButton(
                      label: 'تأكيد الطلب',
                      expand: true,
                      size: AppButtonSize.large,
                      busy: _busy,
                      busyLabel: 'جاري الإرسال...',
                      onPressed: _busy ? null : _placeOrder,
                    ),
                  ],
                ),
        );
      },
    );
  }
}
