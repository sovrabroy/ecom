import '../core/api/json.dart';
import 'brand.dart';
import 'category.dart';
import 'product.dart';

class ProductImage {
  const ProductImage({
    required this.id,
    required this.url,
    this.thumb,
    this.alt,
    this.sortOrder = 0,
  });

  final int id;
  final String url;
  final String? thumb;
  final String? alt;
  final int sortOrder;

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
    id: J.intOf(json['id']),
    url: J.str(json['url']),
    thumb: J.strOrNull(json['thumb']),
    alt: J.strOrNull(json['alt']),
    sortOrder: J.intOf(json['sort_order']),
  );

  static List<ProductImage> listFrom(dynamic value) =>
      J.list(value).map(ProductImage.fromJson).toList(growable: false);
}

/// A purchasable variant (size/colour). The live shop has none yet, so this is
/// parsed permissively — unknown keys are simply ignored.
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.inStock,
    this.sku,
    this.priceLabel,
    this.image,
  });

  final int id;
  final String name;
  final double price;
  final int stock;
  final bool inStock;
  final String? sku;
  final String? priceLabel;
  final String? image;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    final stock = J.intOf(json['stock']);
    return ProductVariant(
      id: J.intOf(json['id']),
      name: J.str(json['name'], J.str(json['title'])),
      price: J.dbl(json['effective_price'], J.dbl(json['price'])),
      stock: stock,
      inStock: J.boolOf(json['in_stock'], stock > 0),
      sku: J.strOrNull(json['sku']),
      priceLabel: J.strOrNull(json['price_label']),
      image: J.strOrNull(json['image']),
    );
  }

  static List<ProductVariant> listFrom(dynamic value) =>
      J.list(value).map(ProductVariant.fromJson).toList(growable: false);
}

/// The full `/products/{slug}` payload.
class ProductDetail {
  const ProductDetail({
    required this.product,
    this.images = const [],
    this.variants = const [],
    this.categories = const [],
    this.brands = const [],
    this.related = const [],
  });

  final Product product;
  final List<ProductImage> images;
  final List<ProductVariant> variants;
  final List<Category> categories;
  final List<Brand> brands;
  final List<Product> related;

  Brand? get primaryBrand => brands.isEmpty ? null : brands.first;
  Category? get primaryCategory => categories.isEmpty ? null : categories.first;

  /// Gallery for the detail carousel: the main product image first, then the
  /// extra media rows, de-duplicated.
  List<String> get gallery {
    final urls = <String>[];
    final main = product.displayImage;
    if (main != null) urls.add(main);
    for (final image in images) {
      if (!urls.contains(image.url)) urls.add(image.url);
    }
    return urls;
  }

  factory ProductDetail.fromJson(Map<String, dynamic> json) => ProductDetail(
    product: Product.fromJson(J.map(json['product'])),
    images: ProductImage.listFrom(json['images']),
    variants: ProductVariant.listFrom(json['variants']),
    categories: Category.listFrom(json['categories']),
    brands: Brand.listFrom(json['brands']),
    related: Product.listFrom(json['related']),
  );
}
