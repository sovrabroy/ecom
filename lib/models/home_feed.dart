import '../core/api/json.dart';
import 'category.dart';
import 'product.dart';

/// `/home` — the four rails the landing screen is built from. The endpoint
/// carries no banner/slider data, so promo cards are app-side.
class HomeFeed {
  const HomeFeed({
    this.featured = const [],
    this.newArrivals = const [],
    this.offers = const [],
    this.categories = const [],
  });

  final List<Product> featured;
  final List<Product> newArrivals;
  final List<Product> offers;
  final List<Category> categories;

  bool get isEmpty =>
      featured.isEmpty &&
      newArrivals.isEmpty &&
      offers.isEmpty &&
      categories.isEmpty;

  factory HomeFeed.fromJson(Map<String, dynamic> json) => HomeFeed(
    featured: Product.listFrom(json['featured']),
    newArrivals: Product.listFrom(json['new_arrivals']),
    offers: Product.listFrom(json['offers']),
    categories: Category.listFrom(json['categories']),
  );
}
