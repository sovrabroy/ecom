import 'package:eco_shop/core/theme/theme.dart';
import 'package:eco_shop/models/category.dart';
import 'package:eco_shop/models/page_meta.dart';
import 'package:eco_shop/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product.fromJson', () {
    test('parses the live product shape', () {
      final product = Product.fromJson({
        'id': 14,
        'name': 'Samsung Galaxy Buds2',
        'slug': 'samsung-galaxy-buds2',
        'price': 12000,
        'sale_price': 9999,
        'effective_price': 9999,
        'price_label': '৳9,999.00',
        'old_price_label': '৳12,000.00',
        'discount_percent': 17,
        'stock': 24,
        'stock_status': 'in_stock',
        'in_stock': true,
        'is_featured': true,
        'rating': null,
        'rating_count': 0,
      });

      expect(product.id, 14);
      expect(product.effectivePrice, 9999);
      expect(product.hasDiscount, isTrue);
      expect(product.hasRating, isFalse);
    });

    test('survives PHP string numbers and nulls', () {
      final product = Product.fromJson({
        'id': '14',
        'name': 'Test',
        'slug': 'test',
        'price': '1200.50',
        'effective_price': null,
        'stock': '0',
        'in_stock': '0',
        'discount_percent': null,
      });

      expect(product.price, 1200.5);
      // effective_price falls back to price when the server omits it.
      expect(product.effectivePrice, 1200.5);
      expect(product.inStock, isFalse);
      expect(product.hasDiscount, isFalse);
    });
  });

  test('PageMeta derives hasMore when the key is missing', () {
    final meta = PageMeta.fromJson({'page': 1, 'per_page': 20, 'last_page': 3});
    expect(meta.hasMore, isTrue);
    expect(PageMeta.fromJson(null).page, 1);
  });

  test('Category.flatten walks the tree', () {
    final tree = Category.listFrom([
      {
        'id': 1,
        'name': 'Electronics',
        'slug': 'electronics',
        'children': [
          {'id': 3, 'parent_id': 1, 'name': 'Smartphones', 'slug': 'smartphones'},
        ],
      },
    ]);

    expect(tree.single.hasChildren, isTrue);
    expect(Category.flatten(tree).map((c) => c.id), [1, 3]);
  });

  test('theme is light only', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.background);
  });
}
