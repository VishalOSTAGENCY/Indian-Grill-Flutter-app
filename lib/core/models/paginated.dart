/// Generic paginated result for the catalogue, which exposes totals via the
/// `X-WP-Total` / `X-WP-TotalPages` response headers.
class Paginated<T> {
  Paginated({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int total;

  bool get hasMore => page < totalPages;
}
