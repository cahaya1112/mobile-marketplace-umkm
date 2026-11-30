class ProductCategory {
  const ProductCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_kategori'] ?? json['id'] ?? 0;
    return ProductCategory(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      name: (json['nama'] ?? json['name'] ?? 'Kategori').toString(),
    );
  }
}
