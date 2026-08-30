import 'dart:async';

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
import 'product_detail_screen.dart';
import 'product_list_screen.dart';

/// Search tab. Suggestions come from `GET /api/suggest?q=`, results from
/// `GET /api/products?q=`. Nothing is stored locally, so what the user sees is
/// always what the catalogue currently holds.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.repository, this.autofocus = false});

  final CatalogRepository? repository;

  /// True when opened from Home's tappable search field, so the keyboard comes
  /// up immediately; false for the persistent bottom-nav tab.
  final bool autofocus;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final CatalogRepository _repo = widget.repository ?? CatalogRepository();
  final _controller = TextEditingController();

  Timer? _debounce;
  List<String> _suggestions = const [];
  List<Product> _results = const [];
  List<Category> _shortcuts = const [];
  bool _searching = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadShortcuts();
  }

  /// Category chips for the pre-search state. A failure here is silent: the
  /// screen is still usable for typing a query.
  Future<void> _loadShortcuts() async {
    try {
      final categories = await _repo.categories();
      if (!mounted) return;
      setState(
        () => _shortcuts = Category.flatten(categories).take(8).toList(),
      );
    } on ApiException catch (_) {
      // Ignored on purpose.
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _suggestions = const [];
        _submitted = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 320), () async {
      try {
        final suggestions = await _repo.suggest(value);
        if (mounted) setState(() => _suggestions = suggestions);
      } on ApiException catch (_) {
        // Suggestions are a nicety; a failure must not disturb typing.
      }
    });
  }

  Future<void> _submit(String term) async {
    final query = term.trim();
    if (query.isEmpty) return;
    _controller.text = query;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _submitted = true;
      _suggestions = const [];
      _error = null;
    });
    try {
      final page = await _repo.products(search: query, perPage: 20);
      if (!mounted) return;
      setState(() {
        _results = page.items;
        _searching = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _searching = false;
      });
    }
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
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.md,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: SearchField(
                controller: _controller,
                autofocus: widget.autofocus,
                onChanged: _onChanged,
                onSubmitted: _submit,
                trailing: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 19),
                        onPressed: () => setState(() {
                          _controller.clear();
                          _suggestions = const [];
                          _results = const [];
                          _submitted = false;
                        }),
                      ),
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_suggestions.isNotEmpty) {
      return ListView.separated(
        padding: AppSpacing.pageH,
        itemCount: _suggestions.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final term = _suggestions[index];
          return ListTile(
            leading: const Icon(Icons.search_rounded, size: 20),
            title: Text(term, style: AppType.body),
            onTap: () => _submit(term),
          );
        },
      );
    }

    if (_searching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return ErrorView(message: _error!, onRetry: () => _submit(_controller.text));
    }

    if (!_submitted) return _Shortcuts(categories: _shortcuts, onOpen: _openCategory);

    if (_results.isEmpty) {
      return EmptyView(
        message: '"${_controller.text}" নামে কিছু পাওয়া যায়নি।\nঅন্য শব্দে খুঁজে দেখুন।',
        icon: Icons.search_off_rounded,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xs,
        AppSpacing.page,
        AppSpacing.huge,
      ),
      itemCount: _results.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        final product = _results[index];
        return ProductCard(
          data: product.cardData,
          onTap: () => _openProduct(product),
        );
      },
    );
  }

  void _openCategory(Category category) {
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
}

/// Before the first search: category shortcuts pulled from `/categories`, so
/// even the empty state is live data rather than invented "trending" terms.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.categories, required this.onOpen});

  final List<Category> categories;
  final ValueChanged<Category> onOpen;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const EmptyView(
        message: 'পণ্যের নাম লিখে খুঁজুন।',
        icon: Icons.manage_search_rounded,
      );
    }

    return ListView(
      padding: AppSpacing.pageAll,
      children: [
        Text('ক্যাটাগরি ধরে দেখুন', style: AppType.label),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final category in categories)
              ActionChip(
                label: Text(category.name),
                onPressed: () => onOpen(category),
              ),
          ],
        ),
      ],
    );
  }
}
