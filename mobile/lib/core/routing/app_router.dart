import 'package:go_router/go_router.dart';

import '../../features/account/account_screen.dart';
import '../../features/account/auth_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/shop/cart_screen.dart';
import '../../features/shop/product_screen.dart';
import '../../features/site/about_screen.dart';
import '../../features/site/careers_screen.dart';
import '../../features/site/contact_screen.dart';
import '../../features/site/faq_screen.dart';
import '../../features/site/home_screen.dart';
import '../../features/site/more_screen.dart';
import '../../features/site/packages_screen.dart';
import '../../features/site/profile_screen.dart';
import '../../features/site/quote_screen.dart';
import '../../features/site/services_screen.dart';
import '../../features/site/shop_screen.dart';
import '../../features/site/training_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String services = '/services';
  static const String packages = '/packages';
  static const String shop = '/shop';
  static const String more = '/more';
  static const String faq = '/faq';
  static const String careers = '/careers';
  static const String training = '/training';
  static const String about = '/about';
  static const String quote = '/quote';
  static const String contact = '/contact';
  static const String profile = '/profile';
  static const String chat = '/chat';
  static const String auth = '/auth';
  static const String account = '/account';
  static const String cart = '/cart';
  static const String product = '/product';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.services,
      name: 'services',
      builder: (context, state) => const ServicesScreen(),
    ),
    GoRoute(
      path: AppRoutes.packages,
      name: 'packages',
      builder: (context, state) => const PackagesScreen(),
    ),
    GoRoute(
      path: AppRoutes.shop,
      name: 'shop',
      builder: (context, state) => const ShopScreen(),
    ),
    GoRoute(
      path: AppRoutes.more,
      name: 'more',
      builder: (context, state) => const MoreScreen(),
    ),
    GoRoute(
      path: AppRoutes.faq,
      name: 'faq',
      builder: (context, state) => const FaqScreen(),
    ),
    GoRoute(
      path: AppRoutes.careers,
      name: 'careers',
      builder: (context, state) => const CareersScreen(),
    ),
    GoRoute(
      path: AppRoutes.training,
      name: 'training',
      builder: (context, state) => const TrainingScreen(),
    ),
    GoRoute(
      path: AppRoutes.about,
      name: 'about',
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: AppRoutes.quote,
      name: 'quote',
      builder: (context, state) => const QuoteScreen(),
    ),
    GoRoute(
      path: AppRoutes.contact,
      name: 'contact',
      builder: (context, state) => const ContactScreen(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.chat,
      name: 'chat',
      builder: (context, state) => const ChatScreen(),
    ),
    GoRoute(
      path: AppRoutes.auth,
      name: 'auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: AppRoutes.account,
      name: 'account',
      builder: (context, state) => const AccountScreen(),
    ),
    GoRoute(
      path: AppRoutes.cart,
      name: 'cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: AppRoutes.product,
      name: 'product',
      builder: (context, state) => ProductScreen(
        product: state.extra as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
    ),
  ],
);
