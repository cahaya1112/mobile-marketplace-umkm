class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.phone,
  });

  final int id;
  final String name;
  final String email;
  final String? role;
  final String? phone;

  /// Mendukung dua bentuk data backend:
  /// - `/api/user` (model Eloquent): `id_pengguna`, `nama`, `peran`
  /// - kontrak login token: `id`, `name`, `role`
  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_pengguna'] ?? json['id'] ?? 0;
    final rawName = json['nama'] ?? json['name'];
    final rawRole = json['peran'] ?? json['role'];
    final rawPhone = json['nomor_telepon'] ?? json['phone'];

    return AppUser(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      name: rawName is String && rawName.trim().isNotEmpty
          ? rawName.trim()
          : 'Pengguna',
      email: (json['email'] as String?)?.trim() ?? '',
      role: rawRole is String ? rawRole : null,
      phone: rawPhone is String ? rawPhone : null,
    );
  }

  String get roleLabel {
    return switch (role?.toUpperCase()) {
      'PEMBELI' || 'CUSTOMER' => 'Pembeli',
      'ADMIN_UMKM' || 'UMKM_OWNER' => 'Pemilik UMKM',
      'SUPER_ADMIN' || 'ADMIN' => 'Admin Platform',
      null || '' => 'Pengguna',
      _ => role!,
    };
  }

  bool get isBuyer {
    final normalized = role?.toUpperCase();
    return normalized == 'PEMBELI' || normalized == 'CUSTOMER';
  }

  String get initials {
    final words = name
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first.substring(0, 1)}${words.last.substring(0, 1)}'
        .toUpperCase();
  }

  String get firstName => name.split(' ').first;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
      };

  /// Ringkasan aman untuk log — tidak pernah memuat kredensial.
  @override
  String toString() => 'AppUser(id: $id, email: $email, role: $role)';
}
