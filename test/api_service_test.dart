import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rinjani_rental_guide/core/network/api_client.dart';
import 'package:rinjani_rental_guide/core/network/api_exception.dart';
import 'package:rinjani_rental_guide/data/services/auth_service.dart';
import 'package:rinjani_rental_guide/data/services/catalog_service.dart';

void main() {
  group('CatalogService', () {
    test('mengirim query yang benar dan mem-parsing pagination', () async {
      final mock = MockClient((request) async {
        expect(request.url.path, '/api/catalog/produk');
        expect(request.url.queryParameters['q'], 'rotan');
        expect(request.url.queryParameters['kategori'], '3');
        expect(request.url.queryParameters['ketersediaan'], 'tersedia');
        expect(request.url.queryParameters['page'], '2');
        expect(request.url.queryParameters['per_page'], '12');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'data': <Map<String, dynamic>>[
              <String, dynamic>{
                'id_produk': 6,
                'nama': 'Lampu Rotan',
                'harga_retail': 150000,
                'berat_gram': 900,
                'gambar': null,
                'kategori': <String, dynamic>{
                  'id_kategori': 3,
                  'nama': 'Rotan',
                },
                'umkm': <String, dynamic>{
                  'id_umkm': 2,
                  'nama': 'Anyaman Pandan Lestari',
                },
                'stok': 21,
                'tersedia': true,
              },
            ],
            'meta': <String, dynamic>{
              'current_page': 2,
              'last_page': 4,
              'per_page': 12,
              'total': 7,
            },
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final service = CatalogService(
        client: ApiClient(client: mock, baseUrl: 'http://example.test/api'),
      );

      final page = await service.fetchProducts(
        query: 'rotan',
        categoryId: 3,
        availability: 'tersedia',
        page: 2,
      );

      expect(page.products, hasLength(1));
      expect(page.products.first.name, 'Lampu Rotan');
      expect(page.meta.currentPage, 2);
      expect(page.meta.hasMore, isTrue);
    });

    test('memetakan 404 menjadi ApiException', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{'message': 'Produk tidak ditemukan.'}),
          404,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final service = CatalogService(
        client: ApiClient(client: mock, baseUrl: 'http://example.test/api'),
      );

      await expectLater(
        service.fetchProduct(999),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'status', 404)
              .having((error) => error.message, 'message',
                  'Produk tidak ditemukan.'),
        ),
      );
    });
  });

  group('AuthService', () {
    test('mem-parsing token + user dari respons login', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/auth/login');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], 'customer@marketplace.com');
        expect(body['password'], 'password123');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'data': <String, dynamic>{
              'token': '1|plain-text-token',
              'user': <String, dynamic>{
                'id_pengguna': 4,
                'nama': 'Customer Pembeli',
                'email': 'customer@marketplace.com',
                'peran': 'PEMBELI',
              },
            },
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final service = AuthService(
        client: ApiClient(client: mock, baseUrl: 'http://example.test/api'),
      );

      final session = await service.login(
        email: 'customer@marketplace.com',
        password: 'password123',
      );

      expect(session.token, '1|plain-text-token');
      expect(session.user.name, 'Customer Pembeli');
      expect(session.user.roleLabel, 'Pembeli');
    });

    test('memberi pesan jelas ketika endpoint login belum terdaftar', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'message': 'The route api/auth/login could not be found.',
          }),
          404,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final service = AuthService(
        client: ApiClient(client: mock, baseUrl: 'http://example.test/api'),
      );

      await expectLater(
        service.login(email: 'a@b.com', password: 'rahasia'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            contains('belum tersedia di backend'),
          ),
        ),
      );
    });

    test('fallback ke /api/user ketika /api/auth/me 404', () async {
      final mock = MockClient((request) async {
        if (request.url.path == '/api/auth/me') {
          return http.Response(
            jsonEncode(<String, dynamic>{'message': 'Not found'}),
            404,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }
        expect(request.url.path, '/api/user');
        expect(request.headers['Authorization'], 'Bearer token-abc');
        return http.Response(
          jsonEncode(<String, dynamic>{
            'id_pengguna': 4,
            'nama': 'Customer Pembeli',
            'email': 'customer@marketplace.com',
            'peran': 'PEMBELI',
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final service = AuthService(
        client: ApiClient(client: mock, baseUrl: 'http://example.test/api'),
      );

      final user = await service.me(token: 'token-abc');
      expect(user.email, 'customer@marketplace.com');
      expect(user.roleLabel, 'Pembeli');
    });
  });
}
