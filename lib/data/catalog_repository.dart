import '../core/api/api_client.dart';
import '../core/api/api_config.dart';
import '../models/models.dart';

/// Sort keys accepted by `/products`.
class ProductSort {
  const ProductSort._();

  static const String newest = 'newest';
  static const String priceAsc = 'price_asc';
  static const String priceDesc = 'price_desc';
  static const String popular = 'popular';
}

/// Read-only catalogue calls: settings, home rails, categories, brands,
/// product listing/search, product detail and reviews.
///
/// Everything here is public — no bearer token required.
class CatalogRepository {
  CatalogRepository({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  // In-memory caches so tab switches don't re-hit the network.
  ShopSettings? _settings;
  List<Category>? _categories;

  Future<ShopSettings> settings({bool refresh = false}) async {
    if (_settings != null && !refresh) return _settings!;
    final res = await _client.get(ApiConfig.settings);
    return _settings = ShopSettings.fromJson(res.map);
  }

  Future<HomeFeed> home() async {
    final res = await _client.get(ApiConfig.home);
    return HomeFeed.fromJson(res.map);
  }

  Future<List<Category>> categories({bool refresh = false}) async {
    if (_categories != null && !refresh) return _categories!;
    final res = await _client.get(ApiConfig.categories);
    return _categories = Category.listFrom(res.data);
  }

  Future<List<Brand>> brands() async {
    final res = await _client.get(ApiConfig.brands);
    return Brand.listFrom(res.data);
  }

  /// Product listing, search and filtering in one call.
  ///
  /// The page-size param must be `per_page` — the server ignores `per`.
  Future<Paged<Product>> products({
    int page = 1,
    int perPage = 20,
    String? search,
    String? categorySlug,
    String? brandSlug,
    String? sort,
    double? minPrice,
    double? maxPrice,
    bool? inStockOnly,
    bool? featuredOnly,
  }) async {
    final res = await _client.get(
      ApiConfig.products,
      query: {
        'page': page,
        'per_page': perPage,
        'q': search,
        'category': categorySlug,
        'brand': brandSlug,
        'sort': sort,
        'min_price': minPrice,
        'max_price': maxPrice,
        'in_stock': inStockOnly == true ? 1 : null,
        'featured': featuredOnly == true ? 1 : null,
      },
    );
    return Paged(
      items: Product.listFrom(res.data),
      meta: PageMeta.fromJson(res.meta),
    );
  }

  Future<ProductDetail> product(String slug) async {
    final res = await _client.get(ApiConfig.product(slug));
    return ProductDetail.fromJson(res.map);
  }

  Future<Paged<Review>> reviews(
    String slug, {
    int page = 1,
    int perPage = 10,
  }) async {
    final res = await _client.get(
      ApiConfig.productReviews(slug),
      query: {'page': page, 'per_page': perPage},
    );
    return Paged(
      items: Review.listFrom(res.data),
      meta: PageMeta.fromJson(res.meta),
    );
  }

  /// Search-as-you-type suggestions. Returns whatever the endpoint gives —
  /// product rows if it is product-shaped, otherwise plain strings.
  Future<List<String>> suggest(String term) async {
    if (term.trim().length < 2) return const [];
    final res = await _client.get(ApiConfig.suggest, query: {'q': term.trim()});
    return res.list
        .map((item) {
          if (item is Map) return (item['name'] ?? item['term'] ?? '').toString();
          return item.toString();
        })
        .where((text) => text.isNotEmpty)
        .toList(growable: false);
  }

  void clearCache() {
    _settings = null;
    _categories = null;
  }
}
