/// The set of `/products` query params the listing screen can vary.
///
/// Kept as one immutable object so the listing screen, the filter sheet and the
/// paging logic all agree on what is currently being asked of the API.
class ProductQuery {
  const ProductQuery({
    this.search,
    this.categorySlug,
    this.brandSlug,
    this.sort,
    this.minPrice,
    this.maxPrice,
    this.inStockOnly = false,
    this.featuredOnly = false,
  });

  final String? search;
  final String? categorySlug;
  final String? brandSlug;
  final String? sort;
  final double? minPrice;
  final double? maxPrice;
  final bool inStockOnly;
  final bool featuredOnly;

  /// How many filters (excluding sort and the screen's own category/search
  /// context) the user has applied — drives the badge on the filter button.
  int get activeFilterCount {
    var count = 0;
    if (brandSlug != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    if (inStockOnly) count++;
    if (featuredOnly) count++;
    return count;
  }

  bool get hasAnyFilter => activeFilterCount > 0 || sort != null;

  ProductQuery copyWith({
    String? search,
    String? categorySlug,
    String? brandSlug,
    String? sort,
    double? minPrice,
    double? maxPrice,
    bool? inStockOnly,
    bool? featuredOnly,
    bool clearSearch = false,
    bool clearCategory = false,
    bool clearBrand = false,
    bool clearSort = false,
    bool clearPrice = false,
  }) {
    return ProductQuery(
      search: clearSearch ? null : (search ?? this.search),
      categorySlug: clearCategory ? null : (categorySlug ?? this.categorySlug),
      brandSlug: clearBrand ? null : (brandSlug ?? this.brandSlug),
      sort: clearSort ? null : (sort ?? this.sort),
      minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
      inStockOnly: inStockOnly ?? this.inStockOnly,
      featuredOnly: featuredOnly ?? this.featuredOnly,
    );
  }

  /// Drops every filter but keeps the context the screen was opened with.
  ProductQuery cleared() => ProductQuery(
    search: search,
    categorySlug: categorySlug,
    sort: sort,
  );
}
