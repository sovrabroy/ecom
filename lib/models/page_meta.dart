import '../core/api/json.dart';

/// Pagination block returned in the API envelope's `meta` key.
///
/// Note: the server reads the page-size query param as **`per_page`** (`per`
/// is silently ignored), so always send `per_page`.
class PageMeta {
  const PageMeta({
    this.page = 1,
    this.perPage = 20,
    this.total = 0,
    this.lastPage = 1,
    this.hasMore = false,
    this.average,
  });

  final int page;
  final int perPage;
  final int total;
  final int lastPage;
  final bool hasMore;

  /// Only present on the reviews endpoint (average rating, null when none).
  final double? average;

  bool get isEmpty => total == 0;
  int get nextPage => page + 1;

  factory PageMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const PageMeta();
    final page = J.intOf(json['page'], 1);
    final lastPage = J.intOf(json['last_page'], 1);
    return PageMeta(
      page: page,
      perPage: J.intOf(json['per_page'], 20),
      total: J.intOf(json['total']),
      lastPage: lastPage,
      // `has_more` is absent on some endpoints, so derive it as a fallback.
      hasMore: J.boolOf(json['has_more'], page < lastPage),
      average: J.dblOrNull(json['average']),
    );
  }
}

/// A page of results plus its meta, so callers can paginate without juggling
/// two return values.
class Paged<T> {
  const Paged({required this.items, required this.meta});

  final List<T> items;
  final PageMeta meta;

  bool get isEmpty => items.isEmpty;
  bool get hasMore => meta.hasMore;

  Paged<T> merge(Paged<T> next) =>
      Paged(items: [...items, ...next.items], meta: next.meta);

  static Paged<T> empty<T>() => Paged<T>(items: <T>[], meta: const PageMeta());
}
