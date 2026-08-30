import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'badges.dart';
import 'shop_image.dart';

/// What a product card needs to draw itself. Kept separate from the API model
/// so the card can be reused for banners, "recently viewed", search results…
class ProductCardData {
  const ProductCardData({
    required this.name,
    required this.priceLabel,
    this.imageUrl,
    this.oldPriceLabel,
    this.discountPercent,
    this.rating,
    this.ratingCount,
    this.stockStatus,
  });

  final String name;

  /// Already formatted by the backend, e.g. "৳ ১,২৫০".
  final String priceLabel;
  final String? imageUrl;
  final String? oldPriceLabel;
  final int? discountPercent;
  final double? rating;
  final int? ratingCount;
  final String? stockStatus;

  bool get hasDiscount =>
      discountPercent != null && discountPercent! > 0 && oldPriceLabel != null;
}

/// Rounded white product card — image on top, name, price row.
///
/// Used both in horizontal rails (fixed [width]) and in the 2-column grid
/// (width left null so the grid decides).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.data,
    this.onTap,
    this.onWishlist,
    this.isWishlisted = false,
    this.width,
  });

  final ProductCardData data;
  final VoidCallback? onTap;
  final VoidCallback? onWishlist;
  final bool isWishlisted;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.rLg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.lavender.withValues(alpha: 0.5),
          highlightColor: AppColors.lavenderSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _imageBlock(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm + 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name,
                      style: AppType.cardTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(data.priceLabel, style: AppType.price),
                        if (data.oldPriceLabel != null) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              data.oldPriceLabel!,
                              style: AppType.priceStruck,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (data.rating != null && data.rating! > 0) ...[
                      const SizedBox(height: 6),
                      RatingChip(
                        rating: data.rating!,
                        count: data.ratingCount,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageBlock() {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ShopImage(
            url: data.imageUrl,
            radius: BorderRadius.zero,
          ),
        ),
        if (data.hasDiscount)
          Positioned(
            top: AppSpacing.xs,
            left: AppSpacing.xs,
            child: DiscountBadge(percent: data.discountPercent!),
          ),
        if (data.stockStatus == 'out_of_stock')
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.62),
              ),
              child: const Center(child: StockBadge(status: 'out_of_stock')),
            ),
          ),
        if (onWishlist != null)
          Positioned(
            top: AppSpacing.xxs,
            right: AppSpacing.xxs,
            child: _WishlistButton(
              active: isWishlisted,
              onTap: onWishlist!,
            ),
          ),
      ],
    );
  }
}

class _WishlistButton extends StatelessWidget {
  const _WishlistButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 17,
            color: active ? AppColors.sale : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}
