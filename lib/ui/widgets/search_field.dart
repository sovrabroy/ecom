import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Pill-shaped search entry. Used as a real field on the search screen and as
/// a tappable "fake" field on Home.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint = 'পণ্য খুঁজুন…',
    this.onTap,
    this.onSubmitted,
    this.onChanged,
    this.readOnly = false,
    this.autofocus = false,
    this.trailing,
  });

  final TextEditingController? controller;
  final String hint;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final bool autofocus;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: AppRadius.rPill,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.md),
          const Icon(Icons.search_rounded, size: 21, color: AppColors.inkMuted),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: AppType.body.copyWith(color: AppColors.ink),
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                hintText: hint,
                hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (trailing != null) trailing!,
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}

/// Round icon button that matches the search field height — used for the
/// cart/notification actions sitting next to it.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final showBadge = badgeCount != null && badgeCount! > 0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.rPill,
            border: Border.all(color: AppColors.border),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.rPill,
            child: InkWell(
              borderRadius: AppRadius.rPill,
              onTap: onTap,
              child: SizedBox(
                height: 50,
                width: 50,
                child: Icon(icon, size: 21, color: AppColors.ink),
              ),
            ),
          ),
        ),
        if (showBadge)
          Positioned(
            top: 6,
            right: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 17),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppRadius.rPill,
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount! > 99 ? '99+' : '$badgeCount',
                style: AppType.badge.copyWith(fontSize: 9.5),
              ),
            ),
          ),
      ],
    );
  }
}
