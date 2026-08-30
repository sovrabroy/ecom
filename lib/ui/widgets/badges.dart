import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Small purple/white pill used for labels like "নতুন" or a category tag.
class SoftPill extends StatelessWidget {
  const SoftPill({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.background = AppColors.lavender,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.rPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppType.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Red discount ribbon on a product image, e.g. "-২৫%".
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.sale,
        borderRadius: AppRadius.rPill,
      ),
      child: Text('-$percent%', style: AppType.badge),
    );
  }
}

/// Stock state chip. Colour carries the meaning, text stays in Bengali.
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.status});

  /// One of `in_stock`, `out_of_stock`, `preorder` — matching the API enum.
  final String status;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color fg;
    late final Color bg;

    switch (status) {
      case 'out_of_stock':
        label = 'স্টকে নেই';
        fg = AppColors.danger;
        bg = AppColors.dangerSoft;
        break;
      case 'preorder':
        label = 'প্রি-অর্ডার';
        fg = AppColors.warning;
        bg = AppColors.warningSoft;
        break;
      default:
        label = 'স্টকে আছে';
        fg = AppColors.success;
        bg = AppColors.successSoft;
    }

    return SoftPill(label: label, color: fg, background: bg);
  }
}

/// Star + number, used on cards and the product page.
class RatingChip extends StatelessWidget {
  const RatingChip({super.key, required this.rating, this.count});

  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 14, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: AppType.caption.copyWith(color: AppColors.inkSoft),
        ),
        if (count != null && count! > 0) ...[
          const SizedBox(width: 3),
          Text('($count)', style: AppType.caption),
        ],
      ],
    );
  }
}
