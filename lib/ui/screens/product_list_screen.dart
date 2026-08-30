import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../data/catalog_repository.dart';
import '../../models/models.dart';
import '../../state/product_query.dart';
import '../widgets/async_states.dart';
import '../widgets/filter_sort_sheet.dart';
import '../widgets/product_card.dart';
import '../widgets/product_card_mapper.dart';
import 'product_detail_screen.dart';

/// `GET /api/products` — one screen for category browsing, search results and
/// the "see all" rails, with infinite scroll driven by the `meta` block.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.title,
    this.query = const ProductQuery(),
    this.repository,
  });

  final String title;
  final ProductQuery query;
  final CatalogRepository? repository;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final CatalogRepository _repo = widget.repository ?? CatalogRepository();
  final _scroll = ScrollController();

  late ProductQuery _query = widget.query;
  final List<Product> _items = [];
  List<Brand> _brands = const [];
  PageMeta _meta = const PageMeta();

  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load();
    loadBrands(_repo).then((brands) {
      if (mounted) setState(() => _brands = brands);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scroll.position;
    if (position.pixels > position.maxScrollExtent - 400) _loadMore();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _fetch(1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _meta = page.meta;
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

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || !_meta.hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _fetch(_meta.nextPage);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _meta = page.meta;
        _loadingMore = false;
      });
    } on ApiException catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  Future<Paged<Product>> _fetch(int page) => _repo.products(
    page: page,
    perPage: 20,
    search: _query.search,
    categorySlug: _query.categorySlug,
    brandSlug: _query.brandSlug,
    sort: _query.sort,
    minPrice: _query.minPrice,
    maxPrice: _query.maxPrice,
    inStockOnly: _query.inStockOnly ? true : null,
    featuredOnly: _query.featuredOnly ? true : null,
  );

  Future<void> _openFilters() async {
    final prices = _items.map((p) => p.effectivePrice).toList()..sort();
    final updated = await showFilterSortSheet(
      context,
      query: _query,
      brands: _brands,
      priceFloor: prices.isEmpty ? null : prices.first.floorToDouble(),
      priceCeiling: prices.isEmpty ? null : prices.last.ceilToDouble(),
    );
    if (updated == null || !mounted) return;
    setState(() => _query = updated);
    _load();
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(slug: product.slug, preview: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title, style: AppType.h3),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _Toolbar(
            query: _query,
            total: _loading ? null : _meta.total,
            onFilter: _openFilters,
            onSortSelected: (value) {
              setState(() => _query = value == null
                  ? _query.copyWith(clearSort: true)
                  : _query.copyWith(sort: value));
              _load();
            },
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const _GridSkeleton();

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          ErrorView(message: _error!, onRetry: _load),
        ],
      );
    }

    if (_items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          EmptyView(
            message: _query.hasAnyFilter
                ? 'এই ফিল্টারে কোনো পণ্য মেলেনি। ফিল্টার বদলে দেখুন।'
                : 'এই তালিকায় এখনো কোনো পণ্য নেই।',
            icon: Icons.search_off_rounded,
            action: _query.hasAnyFilter
                ? OutlinedButton(
                    onPressed: () {
                      setState(() => _query = _query.cleared());
                      _load();
                    },
                    child: const Text('ফিল্টার মুছুন'),
                  )
                : null,
          ),
        ],
      );
    }

    return GridView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      itemCount: _items.length + (_meta.hasMore ? 2 : 0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          return const ShimmerWrap(
            child: SkeletonBox(height: 250, radius: AppRadius.lg),
          );
        }
        final product = _items[index];
        return ProductCard(
          data: product.cardData,
          onTap: () => _openProduct(product),
        );
      },
    );
  }
}
/// Result count + sort/filter controls under the app bar.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.query,
    required this.total,
    required this.onFilter,
    required this.onSortSelected,
  });

  final ProductQuery query;
  final int? total;
  final VoidCallback onFilter;
  final ValueChanged<String?> onSortSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: AppSpacing.pageH,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              total == null ? 'খুঁজছি…' : '$total টি পণ্য',
              style: AppType.bodySmall,
            ),
          ),
          PopupMenuButton<String?>(
            onSelected: onSortSelected,
            position: PopupMenuPosition.under,
            itemBuilder: (context) => [
              for (final option in kSortOptions)
                PopupMenuItem<String?>(
                  value: option.value,
                  child: Text(
                    option.label,
                    style: query.sort == option.value
                        ? AppType.bodyStrong.copyWith(color: AppColors.primary)
                        : AppType.body,
                  ),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem<String?>(
                value: null,
                child: Text('ডিফল্ট'),
              ),
            ],
            child: _PillButton(
              icon: Icons.swap_vert_rounded,
              label: sortLabel(query.sort),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          InkWell(
            borderRadius: AppRadius.rPill,
            onTap: onFilter,
            child: _PillButton(
              icon: Icons.tune_rounded,
              label: 'ফিল্টার',
              count: query.activeFilterCount,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.icon, required this.label, this.count = 0});

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: count > 0 ? AppColors.lavender : AppColors.fill,
        borderRadius: AppRadius.rPill,
        border: Border.all(
          color: count > 0 ? AppColors.primarySoft : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            count > 0 ? '$label ($count)' : label,
            style: AppType.label.copyWith(color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerWrap(
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.page),
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.62,
        children: List.generate(
          6,
          (_) => const SkeletonBox(height: 250, radius: AppRadius.lg),
        ),
      ),
    );
  }
}
