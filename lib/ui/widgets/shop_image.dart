import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Product/banner image with a soft lavender placeholder instead of a spinner,
/// so grids stay calm while things load.
class ShopImage extends StatelessWidget {
  const ShopImage({
    super.key,
    required this.url,
    this.radius,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
  });

  final String? url;
  final BorderRadius? radius;
  final BoxFit fit;
  final double? width;
  final double? height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final borderRadius = radius ?? AppRadius.rMd;
    final hasUrl = url != null && url!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: AppColors.imagePlaceholder,
        ),
        padding: padding,
        child: hasUrl
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: fit,
                width: width,
                height: height,
                fadeInDuration: AppMotion.fast,
                placeholder: (_, __) => const _Placeholder(),
                errorWidget: (_, __, ___) => const _Placeholder(broken: true),
              )
            : const _Placeholder(broken: true),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.broken = false});

  final bool broken;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.imagePlaceholder),
      alignment: Alignment.center,
      child: broken
          ? Icon(
              Icons.image_outlined,
              size: 26,
              color: AppColors.primary.withValues(alpha: 0.28),
            )
          : null,
    );
  }
}
