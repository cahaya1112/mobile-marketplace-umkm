import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/catalog_page.dart';
import '../models/product.dart';
import '../models/product_category.dart';

/// State katalog: pencarian, filter kategori/ketersediaan, dan pagination.
class CatalogController extends ChangeNotifier {
  CatalogController({required CatalogRepository repository})
      : _repository = repository;

  final CatalogRepository _repository;

  final List<Product> _products = <Product>[];
  final List<ProductCategory> _categories = <ProductCategory>[];

  CatalogMeta? _meta;
  String _query = '';
  int? _categoryId;
  String? _availability;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  String? _categoriesError;
  int _requestId = 0;
  bool _disposed = false;
  Timer? _debounce;

  List<Product> get products => List.unmodifiable(_products);
  List<ProductCategory> get categories => List.unmodifiable(_categories);
  CatalogMeta? get meta => _meta;
  String get query => _query;
  int? get categoryId => _categoryId;
  String? get availability => _availability;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  String? get categoriesError => _categoriesError;
  bool get hasMore => _meta?.hasMore ?? false;
  int get total => _meta?.total ?? _products.length;

  Future<void> initialize() async {
    await Future.wait<void>([
      loadCategories(),
      refresh(),
    ]);
  }

  Future<void> loadCategories() async {
    try {
      final result = await _repository.getCategories();
      _categories
        ..clear()
        ..addAll(result);
      _categoriesError = null;
    } on ApiException catch (error) {
      _categoriesError = error.message;
    } catch (error) {
      _categoriesError = 'Kategori tidak dapat dimuat.';
      debugPrint('[CATALOG] Gagal memuat kategori: $error');
    }
    _safeNotify();
  }

  Future<void> refresh() async {
    final request = ++_requestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _safeNotify();

    try {
      final page = await _repository.getProducts(
        query: _query,
        categoryId: _categoryId,
        availability: _availability,
        page: 1,
      );
      if (_disposed || request != _requestId) return;

      _products
        ..clear()
        ..addAll(page.products);
      _meta = page.meta;
    } on ApiException catch (error) {
      if (_disposed || request != _requestId) return;
      _error = error.message;
    } catch (error) {
      if (_disposed || request != _requestId) return;
      _error = 'Katalog tidak dapat dimuat. Coba lagi.';
      debugPrint('[CATALOG] Gagal memuat produk: $error');
    } finally {
      if (!_disposed && request == _requestId) {
        _isLoading = false;
        _safeNotify();
      }
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || _error != null) return;
    final current = _meta;
    if (current == null || !current.hasMore) return;

    _isLoadingMore = true;
    _safeNotify();

    final request = _requestId;
    try {
      final page = await _repository.getProducts(
        query: _query,
        categoryId: _categoryId,
        availability: _availability,
        page: current.currentPage + 1,
      );
      if (_disposed || request != _requestId) return;

      final existingIds = _products.map((product) => product.id).toSet();
      _products.addAll(
        page.products.where((product) => !existingIds.contains(product.id)),
      );
      _meta = page.meta;
    } on ApiException catch (error) {
      if (_disposed || request != _requestId) return;
      _error = error.message;
    } catch (error) {
      if (_disposed || request != _requestId) return;
      _error = 'Gagal memuat produk berikutnya.';
      debugPrint('[CATALOG] Gagal memuat halaman berikutnya: $error');
    } finally {
      if (!_disposed && request == _requestId) {
        _isLoadingMore = false;
        _safeNotify();
      }
    }
  }

  void setQuery(String value) {
    final normalized = value.trim();
    if (_query == normalized) return;
    _query = normalized;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _products.clear();
      _meta = null;
      refresh();
    });
  }

  void submitQuery(String value) {
    _debounce?.cancel();
    _query = value.trim();
    _products.clear();
    _meta = null;
    refresh();
  }

  void selectCategory(int? id) {
    if (_categoryId == id) return;
    _categoryId = id;
    _products.clear();
    _meta = null;
    refresh();
  }

  void setAvailability(String? value) {
    if (_availability == value) return;
    _availability = value;
    _products.clear();
    _meta = null;
    refresh();
  }

  void retry() {
    if (_categories.isEmpty) loadCategories();
    refresh();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
