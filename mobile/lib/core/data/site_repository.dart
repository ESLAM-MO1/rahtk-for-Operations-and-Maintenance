import '../models/catalog.dart';
import '../network/site_api.dart';

final class SiteRepository {
  static final SiteApi _api = SiteApi();

  static Future<Bootstrap> bootstrap({bool refresh = false}) =>
      _api.fetchBootstrap();

  static Future<List<SiteProduct>> products({
    String? query,
    String? category,
  }) => _api.fetchProducts(query: query, category: category);
}
