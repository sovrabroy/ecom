import '../core/api/json.dart';

/// A category node. `/categories` returns a two-level tree; `children` is
/// present but empty on leaf nodes.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
    this.description,
    this.image,
    this.thumb,
    this.productCount = 0,
    this.children = const [],
  });

  final int id;
  final int? parentId;
  final String name;
  final String slug;
  final String? description;
  final String? image;
  final String? thumb;
  final int productCount;
  final List<Category> children;

  bool get isRoot => parentId == null;
  bool get hasChildren => children.isNotEmpty;
  String? get displayImage => image ?? thumb;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: J.intOf(json['id']),
    parentId: J.intOrNull(json['parent_id']),
    name: J.str(json['name']),
    slug: J.str(json['slug']),
    description: J.strOrNull(json['description']),
    image: J.strOrNull(json['image']),
    thumb: J.strOrNull(json['thumb']),
    productCount: J.intOf(json['product_count']),
    children: listFrom(json['children']),
  );

  static List<Category> listFrom(dynamic value) =>
      J.list(value).map(Category.fromJson).toList(growable: false);

  /// Flattens the tree so a chip strip or filter sheet can show every node.
  static List<Category> flatten(List<Category> tree) {
    final out = <Category>[];
    void walk(List<Category> nodes) {
      for (final node in nodes) {
        out.add(node);
        if (node.hasChildren) walk(node.children);
      }
    }

    walk(tree);
    return out;
  }
}
