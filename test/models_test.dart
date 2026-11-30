import 'package:flutter_test/flutter_test.dart';
import 'package:rinjani_rental_guide/core/utils/currency.dart';
import 'package:rinjani_rental_guide/models/app_user.dart';
import 'package:rinjani_rental_guide/models/catalog_page.dart';
import 'package:rinjani_rental_guide/models/product.dart';

void main() {
  group('Product.fromJson', () {
    test('memetakan respons nyata /api/catalog/produk', () {
      final product = Product.fromJson(<String, dynamic>{
        'id_produk': 7,
        'nama': 'Kursi Rotan',
        'deskripsi': 'Kursi Rotan buatan tangan pengrajin lokal.',
        'harga_retail': 350000,
        'berat_gram': 4000,
        'gambar': null,
        'kategori': <String, dynamic>{'id_kategori': 2, 'nama': 'Furnitur'},
        'umkm': <String, dynamic>{
          'id_umkm': 1,
          'nama': 'Anyaman Bambu Sari',
        },
        'stok': 16,
        'tersedia': true,
      });

      expect(product.id, 7);
      expect(product.name, 'Kursi Rotan');
      expect(product.price, 350000);
      expect(product.weightGram, 4000);
      expect(product.category?.name, 'Furnitur');
      expect(product.store?.name, 'Anyaman Bambu Sari');
      expect(product.stock, 16);
      expect(product.available, isTrue);
      expect(product.stockLabel, 'Stok 16');
    });

    test('menangani stok habis dan data opsional kosong', () {
      final product = Product.fromJson(<String, dynamic>{
        'id_produk': 9,
        'nama': 'Topi Anyaman',
        'harga_retail': 45000,
        'stok': 0,
        'tersedia': false,
        'gambar': '',
        'umkm': null,
      });

      expect(product.available, isFalse);
      expect(product.image, isNull);
      expect(product.store, isNull);
      expect(product.stockLabel, 'Stok habis');
    });
  });

  group('AppUser.fromJson', () {
    test('mendukung model Eloquent /api/user', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id_pengguna': 4,
        'nama': 'Customer Pembeli',
        'email': 'customer@marketplace.com',
        'peran': 'PEMBELI',
      });

      expect(user.id, 4);
      expect(user.name, 'Customer Pembeli');
      expect(user.roleLabel, 'Pembeli');
      expect(user.isBuyer, isTrue);
      expect(user.initials, 'CP');
    });

    test('mendukung kontrak token id/name/role', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'id': 2,
        'name': 'Budi Santoso',
        'email': 'budi@example.com',
        'role': 'customer',
      });

      expect(user.roleLabel, 'Pembeli');
      expect(user.firstName, 'Budi');
    });
  });

  test('CatalogMeta membaca pagination Laravel', () {
    final meta = CatalogMeta.fromJson(<String, dynamic>{
      'current_page': 1,
      'last_page': 4,
      'per_page': 2,
      'total': 7,
    }, 2);

    expect(meta.currentPage, 1);
    expect(meta.lastPage, 4);
    expect(meta.total, 7);
    expect(meta.hasMore, isTrue);
  });

  test('formatRupiah memberi pemisah ribuan', () {
    expect(formatRupiah(350000), 'Rp 350.000');
    expect(formatRupiah(45000), 'Rp 45.000');
    expect(formatRupiah(0), 'Rp 0');
  });
}
