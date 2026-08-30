import '../core/api/json.dart';

class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.slug,
    this.logo,
    this.productCount = 0,
  });

  final int id;
  final String name;
  final String slug;
  final String? logo;
  final int productCount;

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: J.intOf(json['id']),
    name: J.str(json['name']),
    slug: J.str(json['slug']),
    logo: J.strOrNull(json['logo']),
    productCount: J.intOf(json['product_count']),
  );

  static List<Brand> listFrom(dynamic value) =>
      J.list(value).map(Brand.fromJson).toList(growable: false);
}
