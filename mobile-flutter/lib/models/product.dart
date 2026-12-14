import 'product_category.dart';
import 'store.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.weightGram = 0,
    this.image,
    this.category,
    this.store,
    this.stock = 0,
    this.available = false,
  });

  final int id;
  final String name;
  final int price;
  final String? description;
  final int weightGram;
  final String? image;
  final ProductCategory? category;
  final StoreSummary? store;
  final int stock;
  final bool available;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_produk'] ?? json['id'] ?? 0;
    final rawPrice = json['harga_retail'] ?? json['harga'] ?? 0;
    final rawWeight = json['berat_gram'] ?? 0;
    final rawStock = json['stok'] ?? 0;
    final rawCategory = json['kategori'];
    final rawStore = json['umkm'] ?? json['toko'];

    return Product(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      name: (json['nama'] ?? json['name'] ?? 'Produk').toString().trim(),
      price: rawPrice is num
          ? rawPrice.toInt()
          : int.tryParse('$rawPrice') ?? 0,
      description: _clean(json['deskripsi'] ?? json['description']),
      weightGram: rawWeight is num
          ? rawWeight.toInt()
          : int.tryParse('$rawWeight') ?? 0,
      image: _clean(json['gambar'] ?? json['image']),
      category: rawCategory is Map<String, dynamic>
          ? ProductCategory.fromJson(rawCategory)
          : null,
      store: rawStore is Map<String, dynamic>
          ? StoreSummary.fromJson(rawStore)
          : null,
      stock:
          rawStock is num ? rawStock.toInt() : int.tryParse('$rawStock') ?? 0,
      available: json['tersedia'] is bool
          ? json['tersedia'] as bool
          : (rawStock is num ? rawStock.toInt() > 0 : false),
    );
  }

  String get stockLabel {
    if (!available || stock <= 0) return 'Stok habis';
    if (stock <= 5) return 'Sisa $stock';
    return 'Stok $stock';
  }

  static String? _clean(dynamic value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
