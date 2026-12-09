import 'package:url_launcher/url_launcher.dart';

abstract final class Links {
  static Future<bool> open(String url) async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null) {
      return false;
    }
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
      if (uri.scheme == 'http' || uri.scheme == 'https') {
        return launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } on Exception {
      return false;
    }
    return false;
  }

  static Future<bool> whatsapp(String number, {String? text}) {
    final String clean = number.replaceAll(RegExp(r'[^0-9]'), '');
    final String query = text == null
        ? ''
        : '?text=${Uri.encodeComponent(text)}';
    return open('https://wa.me/$clean$query');
  }

  static Future<bool> phone(String number) =>
      open('tel:${number.replaceAll(RegExp(r'[^0-9+]'), '')}');

  static Future<bool> mail(String address) => open('mailto:$address');
}
