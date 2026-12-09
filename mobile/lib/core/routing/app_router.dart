import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/account_screen.dart';
import '../../features/account/auth_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/forms/quote_screen.dart';
import '../../features/services/service_detail_screen.dart';
import '../../features/services/services_screen.dart';
import '../../features/shop/cart_screen.dart';
import '../../features/shop/category_screen.dart';
import '../../features/shop/checkout_screen.dart';
import '../../features/shop/delivery_screen.dart';
import '../../features/shop/package_screen.dart';
import '../../features/shop/product_screen.dart';
import '../../features/shop/shop_screen.dart';
import '../../features/site/about_screen.dart';
import '../../features/site/app_shell.dart';
import '../../features/site/careers_screen.dart';
import '../../features/site/contact_screen.dart';
import '../../features/site/faq_screen.dart';
import '../../features/site/home_screen.dart';
import '../../features/site/more_screen.dart';
import '../../features/site/onboarding_screen.dart';
import '../../features/site/packages_screen.dart';
import '../../features/site/profile_screen.dart';
import '../../features/site/quality_screen.dart';
import '../../features/site/referral_screen.dart';
import '../../features/site/search_screen.dart';
import '../../features/site/training_screen.dart';
import '../../features/site/wholesale_screen.dart';
import '../design_system/tokens.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shopNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _packagesNavigatorKey =
    GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.home,
  errorBuilder: (BuildContext context, GoRouterState state) =>
      const _NotFoundScreen(),
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) => AppShell(navigationShell: navigationShell),
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shopNavigatorKey,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.shop,
              builder: (_, _) => const ShopScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: ':category',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (_, GoRouterState state) =>
                      CategoryScreen(slug: state.pathParameters['category']!),
                ),
                GoRoute(
                  path: 'p/:slug',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (_, GoRouterState state) =>
                      ProductScreen(slug: state.pathParameters['slug']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _packagesNavigatorKey,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.packages,
              builder: (_, _) => const PackagesScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: ':slug',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (_, GoRouterState state) =>
                      PackageScreen(slug: state.pathParameters['slug']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.more,
              builder: (_, _) => const MoreScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: AppRoutes.search, builder: (_, _) => const SearchScreen()),
    GoRoute(path: AppRoutes.cart, builder: (_, _) => const CartScreen()),
    GoRoute(
      path: AppRoutes.checkout,
      builder: (_, _) => const CheckoutScreen(),
    ),
    GoRoute(path: AppRoutes.account, builder: (_, _) => const AccountScreen()),
    GoRoute(path: AppRoutes.auth, builder: (_, _) => const AuthScreen()),
    GoRoute(path: AppRoutes.chat, builder: (_, _) => const ChatScreen()),
    GoRoute(
      path: AppRoutes.services,
      builder: (_, _) => const ServicesScreen(),
    ),
    GoRoute(
      path: '${AppRoutes.services}/:kind',
      builder: (_, GoRouterState state) =>
          ServiceDetailScreen(kind: state.pathParameters['kind']!),
    ),
    GoRoute(path: AppRoutes.quote, builder: (_, _) => const QuoteScreen()),
    GoRoute(path: AppRoutes.contact, builder: (_, _) => const ContactScreen()),
    GoRoute(path: AppRoutes.about, builder: (_, _) => const AboutScreen()),
    GoRoute(path: AppRoutes.quality, builder: (_, _) => const QualityScreen()),
    GoRoute(path: AppRoutes.careers, builder: (_, _) => const CareersScreen()),
    GoRoute(
      path: AppRoutes.training,
      builder: (_, _) => const TrainingScreen(),
    ),
    GoRoute(
      path: AppRoutes.wholesale,
      builder: (_, _) => const WholesaleScreen(),
    ),
    GoRoute(
      path: AppRoutes.referral,
      builder: (_, _) => const ReferralScreen(),
    ),
    GoRoute(path: AppRoutes.faq, builder: (_, _) => const FaqScreen()),
    GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfileScreen()),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.delivery,
      builder: (_, _) => const DeliveryScreen(),
    ),
  ],
);

final class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surfaceSunken,
      body: Center(
        child: Text(
          'الصفحة غير موجودة',
          style: AppTypography.title.copyWith(color: palette.textSecondary),
        ),
      ),
    );
  }
}
