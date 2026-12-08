import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';
import '../shop/cart_store.dart';

final class AppActions extends StatelessWidget {
  const AppActions({
    this.showSearch = true,
    this.showAccount = true,
    super.key,
  });

  final bool showSearch;
  final bool showAccount;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showSearch)
          IconButton(
            onPressed: () => context.push(AppRoutes.search),
            icon: Icon(Icons.search, color: palette.textPrimary),
            tooltip: 'بحث',
          ),
        if (showAccount)
          IconButton(
            onPressed: () => context.push(AppRoutes.account),
            icon: Icon(Icons.person_outline, color: palette.textPrimary),
            tooltip: 'حسابي',
          ),
        const CartButton(),
      ],
    );
  }
}

final class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<int>(
      valueListenable: CartStore.countNotifier,
      builder: (BuildContext context, int count, _) {
        return IconButton(
          onPressed: () => context.push(AppRoutes.cart),
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: palette.primary,
            textColor: palette.onPrimary,
            textStyle: AppTypography.micro.copyWith(color: palette.onPrimary),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: palette.textPrimary,
            ),
          ),
          tooltip: 'السلة',
        );
      },
    );
  }
}
