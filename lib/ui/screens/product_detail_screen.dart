import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../data/catalog_repository.dart';
import '../../models/models.dart';
import '../widgets/async_states.dart';
import '../widgets/badges.dart';
import '../widgets/product_card.dart';
import '../widgets/product_card_mapper.dart';
import '../widgets/shop_image.dart';

/// Product page. [preview] is the row we already had from the list, so the
/// name and price render immediately while the full detail loads.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.slug,
    this.preview,
    this.repository,
  });

  final String slug;
  final Product? preview;
  final CatalogRepository? repository;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final CatalogRepository _repo = widget.repository ?? CatalogRepository();
  final PageController _gallery = PageController();

  ProductDetail? _detail;
  String? _error;
  bool _loading = true;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await _repo.product(widget.slug);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _notYet() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('কার্ট শীঘ্রই যোগ করা হবে।')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _detail?.product ?? widget.preview;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          product?.name ?? 'পণ্যের বিবরণ',
          style: AppType.h3,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: _notYet,
            icon: const Icon(Icons.favorite_border_rounded),
          ),
        ],
      ),
      body: _body(product),
      bottomNavigationBar: product == null ? null : _BuyBar(
        product: product,
        onAddToCart: _notYet,
      ),
    );
  }

  Widget _body(Product? product) {
    if (_error != null && _detail == null) {
      return ErrorView(message: _error!, onRetry: _load);
    }
    if (product == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final detail = _detail;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        _Gallery(
          urls: detail?.gallery ??
              (product.displayImage == null
                  ? const <String>[]
                  : <String>[product.displayImage!]),
          controller: _gallery,
          index: _imageIndex,
          onChanged: (i) => setState(() => _imageIndex = i),
          discountPercent: product.hasDiscount ? product.discountPercent : null,
        ),
        Padding(
          padding: AppSpacing.pageAll,
          child: _Summary(product: product, detail: detail),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (detail != null && detail.related.isNotEmpty)
          _Related(products: detail.related),
      ],
    );
  }
}
/// Swipeable image carousel with dot indicators.
class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.urls,
    required this.controller,
    required this.index,
    required this.onChanged,
    this.discountPercent,
  });

  final List<String> urls;
  final PageController controller;
  final int index;
  final ValueChanged<int> onChanged;
  final int? discountPercent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: AppColors.white,
          height: 340,
          width: double.infinity,
          child: urls.isEmpty
              ? const ShopImage(url: null, radius: BorderRadius.zero)
              : PageView.builder(
                  controller: controller,
                  onPageChanged: onChanged,
                  itemCount: urls.length,
                  itemBuilder: (_, i) => ShopImage(
                    url: urls[i],
                    radius: BorderRadius.zero,
                    fit: BoxFit.contain,
                    padding: const EdgeInsets.all(AppSpacing.md),
                  ),
                ),
        ),
        if (discountPercent != null)
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.page,
            child: DiscountBadge(percent: discountPercent!),
          ),
        if (urls.length > 1)
          Positioned(
            bottom: AppSpacing.md,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(urls.length, (i) {
                final active = i == index;
                return AnimatedContainer(
                  duration: AppMotion.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: active ? 18 : 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.borderStrong,
                    borderRadius: AppRadius.rPill,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
/// Name, price, stock, brand/category pills and the description.
class _Summary extends StatelessWidget {
  const _Summary({required this.product, this.detail});

  final Product product;
  final ProductDetail? detail;

  @override
  Widget build(BuildContext context) {
    final brand = detail?.primaryBrand;
    final category = detail?.primaryCategory;
    final description = product.descriptionText ?? product.shortDescription;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            StockBadge(status: product.stockStatus),
            if (brand != null)
              SoftPill(label: brand.name, icon: Icons.verified_outlined),
            if (category != null) SoftPill(label: category.name),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(product.name, style: AppType.h2),
        if (product.hasRating) ...[
          const SizedBox(height: AppSpacing.xs),
          RatingChip(rating: product.rating!, count: product.ratingCount),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(product.priceLabel, style: AppType.priceLarge),
            if (product.oldPriceLabel != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(product.oldPriceLabel!, style: AppType.priceStruck),
            ],
          ],
        ),
        if (product.inStock && product.stock > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text('স্টকে আছে ${product.stock} টি', style: AppType.bodySmall),
        ],
        if (product.sku != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text('SKU: ${product.sku}', style: AppType.caption),
        ],
        if (description != null && description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('বিবরণ', style: AppType.section),
          const SizedBox(height: AppSpacing.xs),
          Text(description, style: AppType.body),
        ],
      ],
    );
  }
}

class _Related extends StatelessWidget {
  const _Related({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.page,
            top: AppSpacing.md,
            bottom: AppSpacing.sm,
          ),
          child: Text('মিলিয়ে দেখুন', style: AppType.h2),
        ),
        SizedBox(
          height: 278,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pageH,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                data: product.cardData,
                width: 164,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(
                      slug: product.slug,
                      preview: product,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Sticky bottom bar: price recap on the left, add-to-cart on the right.
class _BuyBar extends StatelessWidget {
  const _BuyBar({required this.product, required this.onAddToCart});

  final Product product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final available = product.inStock;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: AppShadows.bar,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('মোট দাম', style: AppType.caption),
                Text(product.priceLabel, style: AppType.price),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: available ? onAddToCart : null,
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
                label: Text(available ? 'কার্টে যোগ করুন' : 'স্টকে নেই'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


