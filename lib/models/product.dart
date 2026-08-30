import '../core/api/json.dart';

/// A product as returned by `/products`, `/home` rails and `/products/{slug}`.
///
/// The list and detail payloads share one core shape; detail simply adds a few
/// extra keys, which stay null for list items.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.price,
    required this.effectivePrice,
    required this.priceLabel,
    required this.stock,
    required this.stockStatus,
    required this.inStock,
    required this.isFeatured,
    this.sku,
    this.shortDescription,
    this.salePrice,
    this.oldPriceLabel,
    this.discountPercent = 0,
    this.image,
    this.thumb,
    this.rating,
    this.ratingCount = 0,
    this.variantCount = 0,
    this.descriptionHtml,
    this.descriptionText,
    this.weight,
    this.views,
    this.webUrl,
    this.createdAt,
  });

  final int id;
  final String name;
  final String slug;

  /// Regular price. `effectivePrice` is what the customer actually pays.
  final double price;
  final double? salePrice;
  final double effectivePrice;

  /// Server-formatted money strings, e.g. `৳9,999.00`. Prefer these over
  /// formatting locally so the app always matches the website.
  final String priceLabel;
  final String? oldPriceLabel;
  final int discountPercent;

  final int stock;

  /// `in_stock` | `out_of_stock` | `preorder`
  final String stockStatus;
  final bool inStock;
  final bool isFeatured;

  final String? sku;
  final String? shortDescription;
  final String? image;
  final String? thumb;
  final double? rating;
  final int ratingCount;
  final int variantCount;

  // Detail-only fields.
  final String? descriptionHtml;
  final String? descriptionText;
  final double? weight;
  final int? views;
  final String? webUrl;
  final DateTime? createdAt;

  bool get hasDiscount => discountPercent > 0 && oldPriceLabel != null;
  bool get hasVariants => variantCount > 0;
  bool get hasRating => rating != null && rating! > 0;

  /// Best available image URL, falling back to the thumbnail.
  String? get displayImage => image ?? thumb;

  factory Product.fromJson(Map<String, dynamic> json) {
    final price = J.dbl(json['price']);
    return Product(
      id: J.intOf(json['id']),
      name: J.str(json['name']),
      slug: J.str(json['slug']),
      price: price,
      salePrice: J.dblOrNull(json['sale_price']),
      effectivePrice: J.dbl(json['effective_price'], price),
      priceLabel: J.str(json['price_label']),
      oldPriceLabel: J.strOrNull(json['old_price_label']),
      discountPercent: J.intOf(json['discount_percent']),
      stock: J.intOf(json['stock']),
      stockStatus: J.str(json['stock_status'], 'in_stock'),
      inStock: J.boolOf(json['in_stock'], true),
      isFeatured: J.boolOf(json['is_featured']),
      sku: J.strOrNull(json['sku']),
      shortDescription: J.strOrNull(json['short_description']),
      image: J.strOrNull(json['image']),
      thumb: J.strOrNull(json['thumb']),
      rating: J.dblOrNull(json['rating']),
      ratingCount: J.intOf(json['rating_count']),
      variantCount: J.intOf(json['variant_count']),
      descriptionHtml: J.strOrNull(json['description_html']),
      descriptionText: J.strOrNull(json['description_text']),
      weight: J.dblOrNull(json['weight']),
      views: J.intOrNull(json['views']),
      webUrl: J.strOrNull(json['web_url']),
      createdAt: J.dateOf(json['created_at']),
    );
  }

  static List<Product> listFrom(dynamic value) =>
      J.list(value).map(Product.fromJson).toList(growable: false);
}
