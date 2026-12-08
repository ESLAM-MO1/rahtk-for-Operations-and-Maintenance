import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_router.dart';
import '../../core/session/session_store.dart';
import '../site/app_shell.dart';
import '../site/ui.dart';
import 'cart_store.dart';

final class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

final class _CartScreenState extends State<CartScreen> {
  final TextEditingController addressController = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  Future<void> checkout() async {
    if (!SessionStore.isLoggedIn) {
      await context.push(AppRoutes.auth);
      return;
    }
    if (addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('أدخل العنوان أولاً')));
      return;
    }
    setState(() => busy = true);
    final String? number = await SiteApi().createOrder(
      lines: List<CartLine>.of(CartStore.lines),
      address: addressController.text.trim(),
    );
    if (!mounted) {
      return;
    }
    setState(() => busy = false);
    if (number != null) {
      CartStore.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تم إنشاء الطلب $number')));
      context.go(AppRoutes.account);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر إنشاء الطلب، حاول مرة أخرى')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 2,
      title: 'السلة',
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          const SizedBox(height: AppSpacing.x4),
          if (CartStore.lines.isEmpty)
            rahtkCard(
              content: const Column(
                children: <Widget>[
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 48,
                    color: AppColors.textDisabled,
                  ),
                  SizedBox(height: AppSpacing.x3),
                  Text(
                    'سلتك فاضية',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  Strings.store,
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => context.go(AppRoutes.shop),
                ),
              ],
            )
          else ...<Widget>[
            rahtkCard(
              content: Column(
                children: <Widget>[
                  for (final CartLine line in CartStore.lines)
                    GFListTile(
                      avatar: const GFAvatar(
                        size: 38,
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.primary,
                        child: Icon(Icons.inventory_2_outlined, size: 18),
                      ),
                      titleText: line.nameAr,
                      subTitleText: '${line.unitPrice} ر.س × ${line.qty}',
                      icon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          GFIconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 18,
                            ),
                            type: GFButtonType.transparent,
                            color: AppColors.primary,
                            onPressed: () => setState(
                              () => CartStore.setQty(
                                line.variantId,
                                line.qty - 1,
                              ),
                            ),
                          ),
                          Text('${line.qty}'),
                          GFIconButton(
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 18,
                            ),
                            type: GFButtonType.transparent,
                            color: AppColors.primary,
                            onPressed: () => setState(
                              () => CartStore.setQty(
                                line.variantId,
                                line.qty + 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            rahtkCard(
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const GFTypography(
                    text: 'ملخص الطلب',
                    type: GFTypographyType.typo4,
                    showDivider: false,
                    textColor: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    'المجموع قبل الضريبة والشحن: ${CartStore.subtotal} ر.س',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  const Text(
                    'تُضاف ضريبة القيمة المضافة والشحن حسب المنطقة عند تأكيد الطلب.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  GFTextField(
                    controller: addressController,
                    maxLines: 3,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: 'عنوان التوصيل',
                      filled: true,
                      fillColor: AppColors.surfaceRaised,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.control),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                rahtkButton(
                  busy ? 'جارٍ الإرسال...' : 'تأكيد الطلب',
                  icon: Icons.check_circle_outline,
                  onPressed: busy ? null : checkout,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
