import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../data/catalog_repository.dart';
import '../../models/models.dart';
import '../../state/product_query.dart';

/// Bottom sheet holding both sort and filters.
///
/// Brands come from `/brands` and the price bounds are derived from the
/// products already on screen, so nothing here is hard-coded.
Future<ProductQuery?> showFilterSortSheet(
  BuildContext context, {
  required ProductQuery query,
  required List<Brand> brands,
  double? priceFloor,
  double? priceCeiling,
}) {
  return showModalBottomSheet<ProductQuery>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _FilterSortSheet(
      query: query,
      brands: brands,
      priceFloor: priceFloor,
      priceCeiling: priceCeiling,
    ),
  );
}

/// Sort options the API accepts, with Bengali labels.
const List<({String value, String label})> kSortOptions = [
  (value: 'newest', label: 'নতুন আগে'),
  (value: 'price_asc', label: 'দাম: কম থেকে বেশি'),
  (value: 'price_desc', label: 'দাম: বেশি থেকে কম'),
  (value: 'popular', label: 'জনপ্রিয়'),
];

String sortLabel(String? value) {
  for (final option in kSortOptions) {
    if (option.value == value) return option.label;
  }
  return 'সাজান';
}

class _FilterSortSheet extends StatefulWidget {
  const _FilterSortSheet({
    required this.query,
    required this.brands,
    this.priceFloor,
    this.priceCeiling,
  });

  final ProductQuery query;
  final List<Brand> brands;
  final double? priceFloor;
  final double? priceCeiling;

  @override
  State<_FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<_FilterSortSheet> {
  late ProductQuery _draft = widget.query;
  late final double _floor = widget.priceFloor ?? 0;
  late final double _ceiling = () {
    final top = widget.priceCeiling ?? 0;
    final floor = widget.priceFloor ?? 0;
    // Guard against a single-price catalogue producing a zero-width slider.
    return top > floor ? top : floor + 1000;
  }();

  late RangeValues _range = RangeValues(
    (_draft.minPrice ?? _floor).clamp(_floor, _ceiling),
    (_draft.maxPrice ?? _ceiling).clamp(_floor, _ceiling),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppSpacing.pageAll,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('ফিল্টার ও সাজান', style: AppType.h3)),
                  TextButton(
                    onPressed: () => setState(() {
                      _draft = _draft.cleared().copyWith(clearSort: true);
                      _range = RangeValues(_floor, _ceiling);
                    }),
                    child: const Text('রিসেট'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              Text('সাজান', style: AppType.label),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final option in kSortOptions)
                    ChoiceChip(
                      label: Text(option.label),
                      selected: _draft.sort == option.value,
                      onSelected: (selected) => setState(() {
                        _draft = selected
                            ? _draft.copyWith(sort: option.value)
                            : _draft.copyWith(clearSort: true);
                      }),
                    ),
                ],
              ),

              if (widget.brands.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text('ব্র্যান্ড', style: AppType.label),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final brand in widget.brands)
                      ChoiceChip(
                        label: Text(brand.name),
                        selected: _draft.brandSlug == brand.slug,
                        onSelected: (selected) => setState(() {
                          _draft = selected
                              ? _draft.copyWith(brandSlug: brand.slug)
                              : _draft.copyWith(clearBrand: true);
                        }),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(child: Text('দামের সীমা', style: AppType.label)),
                  Text(
                    '৳${_range.start.round()} – ৳${_range.end.round()}',
                    style: AppType.bodySmall,
                  ),
                ],
              ),
              RangeSlider(
                values: _range,
                min: _floor,
                max: _ceiling,
                divisions: 20,
                labels: RangeLabels(
                  '৳${_range.start.round()}',
                  '৳${_range.end.round()}',
                ),
                onChanged: (value) => setState(() => _range = value),
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('শুধু স্টকে আছে', style: AppType.body),
                value: _draft.inStockOnly,
                onChanged: (value) =>
                    setState(() => _draft = _draft.copyWith(inStockOnly: value)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('শুধু ফিচার্ড পণ্য', style: AppType.body),
                value: _draft.featuredOnly,
                onChanged: (value) =>
                    setState(() => _draft = _draft.copyWith(featuredOnly: value)),
              ),

              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () {
                  final touchedPrice =
                      _range.start > _floor || _range.end < _ceiling;
                  Navigator.pop(
                    context,
                    touchedPrice
                        ? _draft.copyWith(
                            minPrice: _range.start,
                            maxPrice: _range.end,
                          )
                        : _draft.copyWith(clearPrice: true),
                  );
                },
                child: const Text('ফলাফল দেখুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Loads `/brands` once for the sheet. Exposed so the listing screen can
/// prefetch while the user is still scrolling.
Future<List<Brand>> loadBrands(CatalogRepository repo) async {
  try {
    return await repo.brands();
  } catch (_) {
    // A missing brand list should never block filtering by price or stock.
    return const [];
  }
}
