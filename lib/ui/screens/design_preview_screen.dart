import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../widgets/badges.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';

/// A scrollable showcase of the design system with placeholder content.
///
/// It exists so the look and feel can be judged before the live API screens
/// are wired up. Once Home is real, this screen can be deleted.
class DesignPreviewScreen extends StatelessWidget {
  const DesignPreviewScreen({super.key});

  static const List<ProductCardData> _demo = [
    ProductCardData(
      name: 'প্রিমিয়াম কটন পাঞ্জাবি — অফ হোয়াইট',
      priceLabel: '৳ ১,৪৫০',
      oldPriceLabel: '৳ ১,৯৫০',
      discountPercent: 26,
      rating: 4.6,
      ratingCount: 38,
    ),
    ProductCardData(
      name: 'Wireless Earbuds Pro',
      priceLabel: '৳ ২,২৯০',
      rating: 4.2,
      ratingCount: 11,
    ),
    ProductCardData(
      name: 'স্টেইনলেস স্টিল ওয়াটার বোতল ১ লিটার',
      priceLabel: '৳ ৬৫০',
      oldPriceLabel: '৳ ৮০০',
      discountPercent: 19,
    ),
    ProductCardData(
      name: 'Minimal Leather Wallet',
      priceLabel: '৳ ৯৯০',
      stockStatus: 'out_of_stock',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const _PreviewHeader(),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _CategoryStrip(),
                const _PromoBanner(),
                SectionHeader(
                  title: 'অফারে চলছে',
                  subtitle: 'সীমিত সময়ের ছাড়',
                  onAction: () {},
                ),
                _ProductRail(items: _demo),
                SectionHeader(
                  title: 'নতুন এসেছে',
                  onAction: () {},
                ),
                const _PreviewGrid(items: _demo),
                const _ComponentGallery(),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Buttons, inputs, pills and cards on one panel — a quick visual contract
/// check for the design system.
class _ComponentGallery extends StatelessWidget {
  const _ComponentGallery();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.page,
        right: AppSpacing.page,
        top: AppSpacing.xxl,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: AppDecorations.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('কম্পোনেন্ট', style: AppType.h3),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'বাংলা ও English একসাথে — typography, button, input, badge.',
              style: AppType.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(onPressed: () {}, child: const Text('কার্টে যোগ করুন')),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(onPressed: () {}, child: const Text('Buy now')),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              decoration: const InputDecoration(
                labelText: 'মোবাইল নম্বর',
                hintText: '01XXXXXXXXX',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: const [
                SoftPill(label: 'নতুন'),
                StockBadge(status: 'in_stock'),
                StockBadge(status: 'preorder'),
                StockBadge(status: 'out_of_stock'),
                DiscountBadge(percent: 25),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Text('৳ ১,৪৫০', style: AppType.priceLarge),
                const SizedBox(width: AppSpacing.xs),
                Text('৳ ১,৯৫০', style: AppType.priceStruck),
                const Spacer(),
                const RatingChip(rating: 4.6, count: 38),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal product rail.
class _ProductRail extends StatelessWidget {
  const _ProductRail({required this.items});

  final List<ProductCardData> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 278,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pageH,
        itemCount: items.length,
        clipBehavior: Clip.none,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.rLg,
            boxShadow: AppShadows.card,
          ),
          child: ProductCard(
            width: 164,
            data: items[index],
            onWishlist: () {},
            isWishlisted: index == 0,
            onTap: () {},
          ),
        ),
      ),
    );
  }
}

/// Two-column grid, the layout used on category and search results.
class _PreviewGrid extends StatelessWidget {
  const _PreviewGrid({required this.items});

  final List<ProductCardData> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pageH,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: 0.62,
        ),
        itemBuilder: (context, index) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.rLg,
            boxShadow: AppShadows.card,
          ),
          child: ProductCard(
            data: items[index],
            onWishlist: () {},
            onTap: () {},
          ),
        ),
      ),
    );
  }
}

/// Single soft-gradient promo card. One accent gradient only, nothing flashy.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.page,
        right: AppSpacing.page,
        top: AppSpacing.xl,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: AppRadius.rLg,
          boxShadow: AppShadows.button,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ঈদ কালেকশন',
                    style: AppType.h2.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'নির্বাচিত পণ্যে ৩০% পর্যন্ত ছাড়',
                    style: AppType.bodySmall.copyWith(
                      color: AppColors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs + 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.rPill,
                    ),
                    child: Text(
                      'এখন কিনুন',
                      style: AppType.caption.copyWith(
                        color: AppColors.primary,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.local_mall_outlined,
              size: 62,
              color: AppColors.white.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontally scrolling category circles.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  static const List<({String label, IconData icon})> _items = [
    (label: 'ফ্যাশন', icon: Icons.checkroom_outlined),
    (label: 'গ্যাজেট', icon: Icons.headphones_outlined),
    (label: 'ঘর', icon: Icons.chair_outlined),
    (label: 'সৌন্দর্য', icon: Icons.spa_outlined),
    (label: 'বই', icon: Icons.menu_book_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.pageH,
        child: Row(
          children: [
            for (final item in _items)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Column(
                  children: [
                    Container(
                      height: 58,
                      width: 58,
                      decoration: BoxDecoration(
                        color: AppColors.lavenderSoft,
                        borderRadius: AppRadius.rMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(
                        item.icon,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(item.label, style: AppType.caption),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lavender-to-white header with the greeting, search field and cart button.
class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader();

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.heroWash),
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + AppSpacing.md,
          bottom: AppSpacing.lg,
        ),
        child: Padding(
          padding: AppSpacing.pageH,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('স্বাগতম', style: AppType.bodySmall),
                        const SizedBox(height: 2),
                        Text('Eco Shop', style: AppType.h1),
                      ],
                    ),
                  ),
                  const SoftPill(
                    label: 'ডেমো ডিজাইন',
                    icon: Icons.palette_outlined,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Expanded(child: SearchField(readOnly: true)),
                  const SizedBox(width: AppSpacing.sm),
                  CircleIconButton(
                    icon: Icons.shopping_bag_outlined,
                    badgeCount: 3,
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
