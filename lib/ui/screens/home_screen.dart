import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../data/catalog_repository.dart';
import '../../models/models.dart';
import '../../state/product_query.dart';
import '../widgets/async_states.dart';
import '../widgets/product_card.dart';
import '../widgets/product_card_mapper.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import 'product_detail_screen.dart';
import 'product_list_screen.dart';
import 'search_screen.dart';

/// Landing screen: greeting header, category strip, promo card and the three
/// product rails from `/home`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository});

  final CatalogRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final CatalogRepository _repo = widget.repository ?? CatalogRepository();

  HomeFeed? _feed;
  ShopSettings? _settings;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Settings is cached, so this is a single network call after first load.
      final results = await Future.wait([_repo.home(), _repo.settings()]);
      if (!mounted) return;
      setState(() {
        _feed = results[0] as HomeFeed;
        _settings = results[1] as ShopSettings;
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

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          slug: product.slug,
          preview: product,
        ),
      ),
    );
  }

  /// Every rail's "সব দেখুন" and every category tile lands on the same listing
  /// screen; only the [ProductQuery] differs, so the API does the filtering.
  void _openList(String title, ProductQuery query) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductListScreen(
          title: title,
          query: query,
          repository: _repo,
        ),
      ),
    );
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchScreen(repository: _repo, autofocus: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            _repo.clearCache();
            await _load();
          },
          child: _body(),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const _HomeSkeleton();

    if (_error != null) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.18),
          ErrorView(message: _error!, onRetry: _load),
        ],
      );
    }

    final feed = _feed!;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.huge),
      children: [
        _Header(shop: _settings?.shop, onSearchTap: _openSearch),
        if (feed.categories.isNotEmpty)
          _CategoryStrip(
            categories: feed.categories,
            onOpen: (category) => _openList(
              category.name,
              ProductQuery(categorySlug: category.slug),
            ),
          ),
        const _PromoBanner(),
        if (feed.offers.isNotEmpty)
          _ProductRail(
            title: 'অফারে পণ্য',
            subtitle: 'সীমিত সময়ের ছাড়',
            products: feed.offers,
            onTap: _openProduct,
          ),
        if (feed.featured.isNotEmpty)
          _ProductRail(
            title: 'জনপ্রিয় পণ্য',
            products: feed.featured,
            onTap: _openProduct,
            onAction: () => _openList(
              'জনপ্রিয় পণ্য',
              const ProductQuery(featuredOnly: true),
            ),
          ),
        if (feed.newArrivals.isNotEmpty)
          _NewArrivalGrid(
            products: feed.newArrivals,
            onTap: _openProduct,
            onAction: () =>
                _openList('নতুন এসেছে', const ProductQuery(sort: 'newest')),
          ),
        if (feed.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.huge),
            child: EmptyView(message: 'এখনো কোনো পণ্য যোগ করা হয়নি।'),
          ),
      ],
    );
  }
}
/// Greeting + search row on the lavender wash.
class _Header extends StatelessWidget {
  const _Header({this.shop, this.onSearchTap});

  final ShopInfo? shop;
  final VoidCallback? onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroWash),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shop?.tagline ?? 'স্বাগতম', style: AppType.bodySmall),
          const SizedBox(height: 2),
          Text(shop?.name ?? 'Eco Shop', style: AppType.h1),
          const SizedBox(height: AppSpacing.md),
          // No cart icon yet: the backend has no cart endpoint, and this app
          // shows nothing it cannot back with real data.
          SearchField(readOnly: true, onTap: onSearchTap),
        ],
      ),
    );
  }
}

/// Horizontal category tiles built from the live category tree.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.categories, required this.onOpen});

  final List<Category> categories;
  final ValueChanged<Category> onOpen;

  static const List<IconData> _icons = [
    Icons.devices_other_rounded,
    Icons.shopping_bag_outlined,
    Icons.phone_iphone_rounded,
    Icons.laptop_mac_rounded,
    Icons.watch_rounded,
    Icons.headphones_rounded,
    Icons.chair_outlined,
    Icons.sports_basketball_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final items = Category.flatten(categories).take(8).toList();

    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pageH,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final category = items[index];
          return SizedBox(
            width: 76,
            child: InkWell(
              borderRadius: AppRadius.rMd,
              onTap: () => onOpen(category),
              child: Column(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: AppColors.lavenderSoft,
                      borderRadius: AppRadius.rMd,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      _icons[index % _icons.length],
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.name,
                    style: AppType.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
/// Single purple gradient card — the only bold colour block on the screen.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.lg,
        AppSpacing.page,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: AppRadius.rLg,
          boxShadow: AppShadows.raised,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নতুন কালেকশন',
                    style: AppType.h3.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'সারা দেশে দ্রুত ডেলিভারি',
                    style: AppType.bodySmall.copyWith(
                      color: AppColors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.local_shipping_outlined,
              color: AppColors.white,
              size: 38,
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontally scrolling product rail.
class _ProductRail extends StatelessWidget {
  const _ProductRail({
    required this.title,
    required this.products,
    required this.onTap,
    this.subtitle,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final List<Product> products;
  final ValueChanged<Product> onTap;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, subtitle: subtitle, onAction: onAction),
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
                onTap: () => onTap(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Two-column grid for the new-arrivals block.
class _NewArrivalGrid extends StatelessWidget {
  const _NewArrivalGrid({
    required this.products,
    required this.onTap,
    this.onAction,
  });

  final List<Product> products;
  final ValueChanged<Product> onTap;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'নতুন এসেছে',
          subtitle: 'সদ্য যোগ হওয়া পণ্য',
          onAction: onAction,
        ),
        GridView.builder(
          padding: AppSpacing.pageH,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              data: product.cardData,
              onTap: () => onTap(product),
            );
          },
        ),
      ],
    );
  }
}
/// Shimmer placeholder that mirrors the real layout, so the first paint does
/// not jump when data arrives.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerWrap(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.lg,
          AppSpacing.page,
          0,
        ),
        children: [
          const SkeletonBox(width: 120, height: 13),
          const SizedBox(height: AppSpacing.xs),
          const SkeletonBox(width: 190, height: 26),
          const SizedBox(height: AppSpacing.md),
          const SkeletonBox(height: 50, radius: AppRadius.pill),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: List.generate(
              4,
              (_) => const Padding(
                padding: EdgeInsets.only(right: AppSpacing.sm),
                child: SkeletonBox(width: 60, height: 60, radius: AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SkeletonBox(height: 96, radius: AppRadius.lg),
          const SizedBox(height: AppSpacing.lg),
          const SkeletonBox(width: 140, height: 20),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: List.generate(
              2,
              (_) => const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: AppSpacing.sm),
                  child: SkeletonBox(height: 250, radius: AppRadius.lg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



