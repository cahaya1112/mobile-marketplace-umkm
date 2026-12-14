import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/catalog_page.dart';
import '../models/product.dart';
import '../models/product_category.dart';

/// State untuk halaman beranda: produk terbaru + kategori.
class HomeController extends ChangeNotifier {
  HomeController({required CatalogRepository repository})
      : _repository = repository;

  final CatalogRepository _repository;

  List<Product> _products = const <Product>[];
  List<ProductCategory> _categories = const <ProductCategory>[];
  bool _isLoading = true;
  String? _error;
  bool _disposed = false;

  List<Product> get products => _products;
  List<ProductCategory> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      final results = await Future.wait<Object>([
        _repository.getProducts(page: 1, perPage: 8),
        _repository.getCategories(),
      ]);
      if (_disposed) return;

      final page = results[0] as CatalogPage;
      _products = page.products;
      _categories = results[1] as List<ProductCategory>;
      _error = null;
    } on ApiException catch (error) {
      if (_disposed) return;
      _error = error.message;
    } catch (error) {
      if (_disposed) return;
      _error = 'Beranda tidak dapat dimuat. Periksa koneksi ke server.';
      debugPrint('[HOME] Gagal memuat data: $error');
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
