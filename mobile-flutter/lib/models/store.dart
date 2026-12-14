class StoreSummary {
  const StoreSummary({required this.id, required this.name});

  final int id;
  final String name;

  factory StoreSummary.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_umkm'] ?? json['id'] ?? 0;
    return StoreSummary(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      name: (json['nama'] ?? json['name'] ?? 'UMKM').toString(),
    );
  }
}

class StoreDetail {
  const StoreDetail({
    required this.id,
    required this.name,
    this.description,
    this.address,
    this.contact,
    this.logo,
    this.productCount = 0,
  });

  final int id;
  final String name;
  final String? description;
  final String? address;
  final String? contact;
  final String? logo;
  final int productCount;

  factory StoreDetail.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_umkm'] ?? json['id'] ?? 0;
    final rawCount = json['jumlah_produk'] ?? 0;
    final name = json['nama'] ?? json['name'];

    return StoreDetail(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      name: name is String && name.trim().isNotEmpty ? name.trim() : 'UMKM',
      description: _clean(json['deskripsi'] ?? json['description']),
      address: _clean(json['alamat'] ?? json['address']),
      contact: _clean(json['kontak'] ?? json['contact']),
      logo: _clean(json['logo']),
      productCount:
          rawCount is num ? rawCount.toInt() : int.tryParse('$rawCount') ?? 0,
    );
  }

  static String? _clean(dynamic value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
