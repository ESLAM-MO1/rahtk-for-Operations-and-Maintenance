import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/qty_stepper.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/money/money.dart';
import '../../core/routing/app_routes.dart';
import 'cart_store.dart';

final class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<int>(
      valueListenable: CartStore.countNotifier,
      builder: (BuildContext context, int _, _) {
        final List<CartLine> lines = CartStore.lines;
        return Scaffold(
          backgroundColor: palette.surface,
          appBar: AppBar(
            title: Text(lines.isEmpty ? 'السلة' : 'السلة (${CartStore.count})'),
          ),
          bottomNavigationBar: lines.isEmpty
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.all(AppSpacing.x4),
                  child: AppButton(
                    label: 'إتمام الطلب  •  ${Money.sar(CartStore.subtotal)}',
                    icon: Icons.arrow_back,
                    expand: true,
                    size: AppButtonSize.large,
                    onPressed: () => context.push(AppRoutes.checkout),
                  ),
                ),
          body: lines.isEmpty
              ? StateMessage(
                  icon: Icons.shopping_bag_outlined,
                  title: 'سلتك فاضية',
                  body: 'ابدأ من المتجر وأضف منتجاتك، ونوصلها لبابك.',
                  actionLabel: 'تسوق الآن',
                  onAction: () => context.go(AppRoutes.shop),
                )
              : ListView(
                  padding:
                      const EdgeInsets.all(AppSpacing.x4) +
                      bottomInset(context),
                  children: <Widget>[
                    for (final CartLine line in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                        child: AppCard(
                          padding: const EdgeInsets.all(AppSpacing.x3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.control,
                                ),
                                child: SizedBox(
                                  width: 72,
                                  height: 72,
                                  child: BrandImage(line.imageUrl),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      line.nameAr,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.label.copyWith(
                                        color: palette.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      <String>[
                                        line.sizeLabel,
                                        if (line.scentLabel != null)
                                          line.scentLabel!,
                                      ].join(' • '),
                                      style: AppTypography.micro.copyWith(
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.x2),
                                    Row(
                                      children: <Widget>[
                                        QtyStepper(
                                          value: line.qty,
                                          onChanged: (int value) =>
                                              CartStore.setQty(
                                                line.variantId,
                                                value,
                                              ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          Money.sar(line.total),
                                          style: AppTypography.label.copyWith(
                                            color: palette.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    CartStore.remove(line.variantId),
                                icon: Icon(
                                  Icons.close,
                                  size: 18,
                                  color: palette.textDisabled,
                                ),
                                tooltip: 'إزالة',
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.x2),
                    AppBand(
                      child: Column(
                        children: <Widget>[
                          _SummaryRow(
                            label: 'المجموع',
                            value: Money.sar(CartStore.subtotal),
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          _SummaryRow(
                            label: 'التوصيل',
                            value: CartStore.subtotal >= 30000
                                ? 'مجاني'
                                : 'يحدد عند التأكيد',
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          Divider(color: palette.border, height: 1),
                          const SizedBox(height: AppSpacing.x3),
                          _SummaryRow(
                            label: 'الإجمالي',
                            value: Money.sar(CartStore.subtotal),
                            strong: true,
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'الأسعار تشمل ضريبة القيمة المضافة',
                              style: AppTypography.micro.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppButton(
                      label: 'متابعة التسوق',
                      variant: AppButtonVariant.outline,
                      expand: true,
                      onPressed: () => context.go(AppRoutes.shop),
                    ),
                    const SizedBox(height: AppSpacing.x6),
                  ],
                ),
        );
      },
    );
  }
}

final class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      children: <Widget>[
        Text(
          label,
          style: (strong ? AppTypography.label : AppTypography.caption)
              .copyWith(
                color: strong ? palette.textPrimary : palette.textSecondary,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
              ),
        ),
        const Spacer(),
        Text(
          value,
          style: (strong ? AppTypography.title : AppTypography.label).copyWith(
            color: strong ? palette.primary : palette.textPrimary,
          ),
        ),
      ],
    );
  }
}
