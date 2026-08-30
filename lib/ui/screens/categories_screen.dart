import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/theme.dart';
import '../../data/catalog_repository.dart';
import '../../models/models.dart';
import '../../state/product_query.dart';
import '../widgets/async_states.dart';
import 'product_list_screen.dart';

/// `GET /api/categories` — the full tree. Parents become sections, children
/// become tappable tiles; both open the product listing filtered by slug.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, this.repository});

  final CatalogRepository? repository;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final CatalogRepository _repo = widget.repository ?? CatalogRepository();

  List<Category>? _categories;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final categories = await _repo.categories(refresh: refresh);
      if (!mounted) return;
      setState(() {
        _categories = categories;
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

  void _open(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductListScreen(
          title: category.name,
          query: ProductQuery(categorySlug: category.slug),
          repository: _repo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('ক্যাটাগরি', style: AppType.h3)),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _load(refresh: true),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return ShimmerWrap(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: AppSpacing.pageAll,
          children: List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: SkeletonBox(height: 118, radius: AppRadius.lg),
            ),
          ),
        ),
      );
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          ErrorView(message: _error!, onRetry: _load),
        ],
      );
    }

    final categories = _categories ?? const <Category>[];
    if (categories.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          EmptyView(message: 'কোনো ক্যাটাগরি পাওয়া যায়নি।'),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => _CategoryBlock(
        category: categories[index],
        onOpen: _open,
      ),
    );
  }
}

/// A parent category card with its children listed underneath.
class _CategoryBlock extends StatelessWidget {
  const _CategoryBlock({required this.category, required this.onOpen});

  final Category category;
  final ValueChanged<Category> onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => onOpen(category),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppColors.lavenderSoft,
                      borderRadius: AppRadius.rSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.category_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name, style: AppType.section),
                        Text(
                          '${category.productCount} টি পণ্য',
                          style: AppType.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.inkFaint,
                  ),
                ],
              ),
            ),
          ),
          if (category.hasChildren) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final child in category.children)
                    ActionChip(
                      label: Text('${child.name} · ${child.productCount}'),
                      onPressed: () => onOpen(child),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
