import 'product.dart';

class CatalogMeta {
  const CatalogMeta({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 12,
    this.total = 0,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;

  factory CatalogMeta.fromJson(Map<String, dynamic>? json, int itemCount) {
    if (json == null) {
      return CatalogMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: itemCount,
        total: itemCount,
      );
    }

    int read(String key, int fallback) {
      final value = json[key];
      return value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
    }

    return CatalogMeta(
      currentPage: read('current_page', 1),
      lastPage: read('last_page', 1),
      perPage: read('per_page', itemCount),
      total: read('total', itemCount),
    );
  }

  CatalogMeta copyWith({int? total}) => CatalogMeta(
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: perPage,
        total: total ?? this.total,
      );
}

class CatalogPage {
  const CatalogPage({
    required this.products,
    required this.meta,
  });

  final List<Product> products;
  final CatalogMeta meta;
}
