abstract final class AppRoutes {
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String delivery = '/delivery';
  static const String shop = '/shop';
  static const String search = '/search';
  static const String packages = '/packages';
  static const String services = '/services';
  static const String quote = '/quote';
  static const String contact = '/contact';
  static const String about = '/about';
  static const String quality = '/quality';
  static const String careers = '/careers';
  static const String training = '/training';
  static const String wholesale = '/wholesale';
  static const String referral = '/referral';
  static const String faq = '/faq';
  static const String profile = '/profile';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String account = '/account';
  static const String auth = '/auth';
  static const String chat = '/chat';
  static const String more = '/more';

  static String category(String slug) => '/shop/$slug';

  static String product(String slug) => '/shop/p/$slug';

  static String package(String slug) => '/packages/$slug';

  static String service(String kind) => '/services/$kind';
}
