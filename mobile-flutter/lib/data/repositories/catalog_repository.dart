import '../../models/catalog_page.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../models/store.dart';
import '../services/catalog_service.dart';

/// Lapisan repository katalog.
///
/// UI/controller tidak memanggil HTTP secara langsung; semua akses data
/// melewati repository agar mudah diuji dan dikembangkan.
class CatalogRepository {
  CatalogRepository({required CatalogService service}) : _service = service;

  final CatalogService _service;

  Future<CatalogPage> getProducts({
    String? query,
    int? categoryId,
    int? storeId,
    String? availability,
    int page = 1,
    int perPage = 12,
  }) {
    return _service.fetchProducts(
      query: query,
      categoryId: categoryId,
      storeId: storeId,
      availability: availability,
      page: page,
      perPage: perPage,
    );
  }

  Future<Product> getProduct(int id) => _service.fetchProduct(id);

  Future<List<ProductCategory>> getCategories() => _service.fetchCategories();

  Future<StoreDetail> getStore(int id) => _service.fetchStore(id);
}
