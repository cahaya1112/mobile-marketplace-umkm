import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/catalog_page.dart';
import '../../models/product.dart';
import '../../models/product_category.dart';
import '../../models/store.dart';

/// Klien untuk API katalog publik Laravel.
///
/// Kontrak aktual (app/Modules/Catalog/routes/api.php):
/// - GET /api/catalog/produk?q=&kategori=&umkm=&ketersediaan=&per_page=&page=
///   -> { data: [...], meta: { current_page, last_page, per_page, total } }
/// - GET /api/catalog/produk/{id} -> { data: {...} }
/// - GET /api/catalog/kategori   -> { data: [...] }
/// - GET /api/catalog/umkm/{id}  -> { data: {...} }
class CatalogService {
  CatalogService({required this.client});

  final ApiClient client;

  Future<CatalogPage> fetchProducts({
    String? query,
    int? categoryId,
    int? storeId,
    String? availability,
    int page = 1,
    int perPage = 12,
  }) async {
    final raw = await client.get(
      '/catalog/produk',
      query: <String, dynamic>{
        'q': query,
        'kategori': categoryId,
        'umkm': storeId,
        'ketersediaan': availability,
        'page': page,
        'per_page': perPage,
      },
    );

    final map = _asMap(raw);
    final list = map['data'];
    if (list is! List) {
      throw const ApiException('Format daftar produk dari server tidak sesuai.');
    }

    final products = list
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);

    final metaRaw = map['meta'];
    return CatalogPage(
      products: products,
      meta: CatalogMeta.fromJson(
        metaRaw is Map<String, dynamic> ? metaRaw : map,
        products.length,
      ),
    );
  }

  Future<Product> fetchProduct(int id) async {
    final raw = await client.get('/catalog/produk/$id');
    final map = _asMap(raw);
    final data = map['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Detail produk tidak ditemukan.');
    }
    return Product.fromJson(data);
  }

  Future<List<ProductCategory>> fetchCategories() async {
    final raw = await client.get('/catalog/kategori');
    final map = _asMap(raw);
    final list = map['data'];
    if (list is! List) {
      throw const ApiException('Format daftar kategori dari server tidak sesuai.');
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(ProductCategory.fromJson)
        .where((category) => category.id > 0)
        .toList(growable: false);
  }

  Future<StoreDetail> fetchStore(int id) async {
    final raw = await client.get('/catalog/umkm/$id');
    final map = _asMap(raw);
    final data = map['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Informasi UMKM tidak ditemukan.');
    }
    return StoreDetail.fromJson(data);
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException('Respons server bukan objek JSON yang valid.');
  }
}
