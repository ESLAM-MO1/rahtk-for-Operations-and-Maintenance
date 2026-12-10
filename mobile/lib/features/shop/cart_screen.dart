import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/qty_stepper.dart';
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
        final bool canGoBack = context.canPop();
        return Scaffold(
          backgroundColor: palette.surface,
          appBar: AppBar(
            backgroundColor: palette.surface,
            centerTitle: true,
            leadingWidth: canGoBack ? 56 : null,
            leading: canGoBack
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.x4,
                    ),
                    child: _RoundBack(onTap: () => context.pop()),
                  )
                : null,
            actions: canGoBack ? const <Widget>[SizedBox(width: 56)] : null,
            title: Text(
              lines.isEmpty ? 'السلة' : 'السلة (${CartStore.count})',
              style: AppTypography.titleLarge.copyWith(
                fontSize: 18,
                color: palette.textPrimary,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: palette.border),
            ),
          ),
          bottomNavigationBar: lines.isEmpty ? null : const _CheckoutBar(),
          body: lines.isEmpty
              ? const _EmptyCart()
              : ListView(
                  padding:
                      const EdgeInsets.all(AppSpacing.x4) +
                      bottomInset(context),
                  children: <Widget>[
                    for (final CartLine line in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                        child: _CartLineCard(line: line),
                      ),
                    const SizedBox(height: AppSpacing.x2),
                    const _OrderSummary(),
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

final class _RoundBack extends StatelessWidget {
  const _RoundBack({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Center(
      child: Material(
        color: palette.surfaceRaised,
        shape: CircleBorder(side: BorderSide(color: palette.border)),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.arrow_back,
              size: AppSize.iconMedium,
              color: palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

final class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.x4),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.x6),
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 144,
                height: 144,
                decoration: BoxDecoration(
                  color: palette.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 56,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              Text(
                'سلتك فاضية',
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'ابدأ من المتجر وأضف منتجاتك، ونوصلها لبابك.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppButton(
                label: 'تسوق الآن',
                icon: Icons.storefront_outlined,
                expand: true,
                size: AppButtonSize.large,
                onPressed: () => context.go(AppRoutes.shop),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _CartLineCard extends StatelessWidget {
  const _CartLineCard({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final String variant = <String>[
      line.sizeLabel,
      if (line.scentLabel != null) line.scentLabel!,
    ].join(' • ');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        line.nameAr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => CartStore.remove(line.variantId),
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: palette.textDisabled,
                      ),
                      tooltip: 'إزالة',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: AppSize.touchTarget,
                        minHeight: AppSize.touchTarget,
                      ),
                    ),
                  ],
                ),
                Text(
                  variant,
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Row(
                  children: <Widget>[
                    QtyStepper(
                      value: line.qty,
                      onChanged: (int value) =>
                          CartStore.setQty(line.variantId, value),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        Money.sar(line.total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title.copyWith(
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _OrderSummary extends StatelessWidget {
  const _OrderSummary();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
      child: Column(
        children: <Widget>[
          _SummaryRow(label: 'المجموع', value: Money.sar(CartStore.subtotal)),
          const SizedBox(height: AppSpacing.x2),
          _SummaryRow(
            label: 'التوصيل',
            value: CartStore.subtotal >= 30000 ? 'مجاني' : 'يحدد عند التأكيد',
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
              style: AppTypography.micro.copyWith(color: palette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

final class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(AppSpacing.x4),
        child: AppButton(
          label: 'إتمام الطلب  •  ${Money.sar(CartStore.subtotal)}',
          icon: Icons.arrow_forward,
          expand: true,
          size: AppButtonSize.large,
          onPressed: () => context.push(AppRoutes.checkout),
        ),
      ),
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
