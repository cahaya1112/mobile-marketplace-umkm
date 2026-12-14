# Pasar UMKM — Aplikasi Mobile Marketplace UMKM

Aplikasi mobile Flutter untuk **Marketplace Produk UMKM Multi-Client** berbasis REST API Node.js + Express. Aplikasi mengambil data autentikasi dan
katalog dari backend Express yang diarahkan ke database MySQL Marketplace.


## Identitas Aplikasi

| Item | Nilai |
| --- | --- |
| Nama | **Pasar UMKM** |
| Tagline | Marketplace Produk UMKM |
| Peran pengguna | Pembeli (PEMBELI) |
| Platform | Android, iOS, Flutter Web |
| Bahasa UI | Indonesia |
| Warna utama | Green Bamboo `#3A5A40`, Brown Woven `#D4A373`, Cream Milk `#FAEDCD`, Charcoal Black `#000000` |

## Teknologi

- Flutter 3.47 / Dart 3.13
- `http` — komunikasi REST API
- `flutter_secure_storage` — penyimpanan token, bukan SharedPreferences
- `google_fonts` — tipografi Plus Jakarta Sans
- State management bawaan Flutter (`ChangeNotifier` + `ListenableBuilder`),
  tanpa dependency state management tambahan
- Backend API: Node.js + Express + MySQL

## Struktur Folder

```text
lib/
├── main.dart                     # Composition root (DI service + repository)
├── app.dart                      # MaterialApp + AuthGate (splash/login/shell)
├── core/
│   ├── config/api_config.dart    # Base URL, origin media, override dart-define
│   ├── config/app_constants.dart # Identitas aplikasi
│   ├── network/api_client.dart   # HTTP, header, timeout, error mapping
│   ├── network/api_exception.dart
│   ├── utils/                    # Rupiah, validasi, ikon kategori
│   ├── app_motion.dart
│   └── app_route.dart
├── data/
│   ├── services/auth_service.dart
│   ├── services/catalog_service.dart
│   ├── repositories/auth_repository.dart
│   └── repositories/catalog_repository.dart
├── models/
│   ├── app_user.dart
│   ├── auth_session.dart
│   ├── product.dart
│   ├── product_category.dart
│   ├── store.dart
│   └── catalog_page.dart
├── providers/
│   ├── auth_controller.dart
│   ├── catalog_controller.dart
│   └── home_controller.dart
├── screens/
│   ├── splash_screen.dart
│   ├── main_shell.dart
│   ├── auth/login_screen.dart
│   ├── home/home_screen.dart
│   ├── catalog/catalog_screen.dart
│   ├── product/product_detail_screen.dart
│   ├── cart/cart_screen.dart
│   ├── orders/orders_screen.dart
│   └── profile/profile_screen.dart
├── theme/
│   ├── app_colors.dart
│   └── app_theme.dart
└── widgets/
    ├── product_card.dart
    ├── product_image.dart
    ├── state_view.dart
    ├── unavailable_feature_view.dart
    ├── brand_mark.dart
    └── ...
```

## Fitur

| Fitur | Status | Keterangan |
| --- | --- | --- |
| Splash screen | Selesai | Identitas Pasar UMKM, memeriksa sesi tersimpan, jeda minimum 900 ms. |
| Login email/password | Client selesai, backend belum aktif | Memanggil `POST /api/auth/login`, menyimpan token aman, menampilkan error 401/403/404/422/500. Route backend saat ini 404. |
| Logout | Selesai | Konfirmasi dialog, mencabut token server bila endpoint tersedia, selalu menghapus token lokal. |
| Auto-login | Selesai | Token dipulihkan dari secure storage dan divalidasi ke `/api/auth/me` atau fallback `/api/user`. |
| Mode jelajah | Selesai | Pengguna dapat membuka katalog tanpa login karena API katalog bersifat publik. |
| Home | Selesai | Brand, banner UMKM, kategori dari API, produk terbaru dari API, navigasi ke katalog/keranjang/pesanan/profil. |
| Katalog | Selesai | Data asli, grid responsif, pencarian debounce, filter kategori, filter ketersediaan, pagination infinite scroll, pull-to-refresh. |
| Detail produk | Selesai | Gambar, nama, harga retail, deskripsi, kategori, stok, berat, dan profil UMKM dari API. |
| Profil UMKM | Selesai | Bottom sheet berisi deskripsi, alamat, kontak (dapat disalin), jumlah produk. |
| Profil pengguna | Selesai | Nama, email, peran, token ter-mask, base URL API, periksa sesi, logout. |
| Keranjang | Belum tersedia | Backend belum punya API mobile; tidak diisi data palsu. |
| Pesanan | Belum tersedia | Route web `/pesanan-saya` belum diekspos sebagai API token. |
| Checkout/pembayaran | Belum tersedia | Hanya route web sesi + CSRF. |

## Konfigurasi Base URL

Base URL terpusat di `lib/core/config/api_config.dart` dan dapat diganti tanpa
mengedit kode:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Nilai default:

| Target | Base URL |
| --- | --- |
| Android Emulator | `http://10.0.2.2:8000/api` |
| iOS Simulator / desktop | `http://127.0.0.1:8000/api` |
| Flutter Web | `http://127.0.0.1:8000/api` |
| HP fisik | Wajib override dengan IP LAN komputer |

Contoh HP fisik:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

`http://10.0.2.2` adalah alias `localhost` komputer dari dalam emulator
Android. Pastikan HP dan komputer berada di jaringan yang sama, lalu jalankan
Laravel dengan host `0.0.0.0`:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Aplikasi sudah mengaktifkan izin internet dan cleartext HTTP untuk pengembangan
lokal di Android (`android:usesCleartextTraffic="true"`) serta ATS lokal di iOS.
Untuk produksi gunakan HTTPS.

## Cara Menjalankan

### 1. Jalankan backend Laravel

```bash
cd "D:\MOBILE(inter)\marketplace-umkm-multi-client"
php artisan serve --host=0.0.0.0 --port=8000
```

Pastikan database MySQL sudah dimigrasikan dan di-seed. Akun pembeli dapat
dilihat di `database/seeders/DatabaseSeeder.php`. Jangan menaruh kredensial
database di aplikasi Flutter.

### 2. Jalankan aplikasi Flutter

```bash
cd "D:\MOBILE(inter)\mobile-rinjani-rental-guide"
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Untuk Flutter Web:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

### 3. Flutter Web dan CORS

Laravel proyek ini belum memiliki `config/cors.php`. Browser akan memblokir
request lintas origin (`localhost:xxxx` → `localhost:8000`). Pilihan:

- Uji dengan Chrome flag `--disable-web-security` (hanya untuk pengembangan), atau
- Tambahkan konfigurasi CORS di backend yang mengizinkan origin Flutter Web.

Android dan iOS tidak memerlukan CORS.

## Menghubungkan ke Laravel

1. Jalankan Laravel di port `8000`.
2. Tentukan base URL sesuai perangkat.
3. Buka aplikasi. Splash akan memeriksa sesi.
4. Pilih **Jelajahi katalog tanpa masuk** untuk menguji katalog publik, atau
   login jika endpoint auth mobile sudah tersedia.
5. Katalog, kategori, detail produk, dan profil UMKM langsung berasal dari
   database marketplace.

### Login backend

Saat audit, `POST /api/auth/login` mengembalikan **HTTP 404**. Route
`app/Modules/Auth/Routes/api.php` belum dimuat karena `AuthServiceProvider`
tidak terdaftar, dan `AuthController` yang ada adalah login sesi web (redirect),
bukan penerbit Sanctum token. Aplikasi **tidak mengarang token** dan tidak
memakai login dummy. Detail perbaikan backend ada di
[`API_INTEGRATION.md`](API_INTEGRATION.md).

## Endpoint yang Digunakan

| Fitur | Method | Endpoint | Status uji |
| --- | --- | --- | --- |
| Login | POST | `/api/auth/login` | 404 — backend belum aktif |
| Logout | POST | `/api/auth/logout` | 404 — backend belum aktif |
| Profil sesi | GET | `/api/auth/me` → fallback `/api/user` | `/api/user` aktif (401 tanpa token) |
| Katalog | GET | `/api/catalog/produk` | 200 |
| Pencarian/filter | GET | `/api/catalog/produk?q=&kategori=&ketersediaan=&page=&per_page=` | 200 |
| Detail produk | GET | `/api/catalog/produk/{id}` | 200 |
| Kategori | GET | `/api/catalog/kategori` | 200 |
| Profil UMKM | GET | `/api/catalog/umkm/{id}` | 200 |
| Keranjang | — | route web `/keranjang` | tidak dipakai |
| Pesanan | — | route web `/pesanan-saya` | tidak dipakai |

Tabel lengkap dan contoh JSON ada di [`API_INTEGRATION.md`](API_INTEGRATION.md).

## Hasil Pengujian

Perintah dan hasil:

```text
flutter pub get    -> Berhasil (Got dependencies)
flutter analyze    -> No issues found!
flutter test       -> 11 tests passed
```

Pengujian manual API Laravel (server lokal):

| Uji | Hasil |
| --- | --- |
| `GET /api/catalog/produk?per_page=2` | 200, 2 produk, `meta.total=7` |
| `GET /api/catalog/produk/7` | 200, produk "Kursi Rotan" |
| `GET /api/catalog/kategori` | 200, 3 kategori |
| `GET /api/catalog/umkm/1` | 200, "Anyaman Bambu Sari" |
| `POST /api/auth/login` | 404 (belum terdaftar) |
| `GET /api/user` tanpa token | 401 (Sanctum aktif) |

Unit test mencakup parsing produk nyata, pagination, user Eloquent, format
rupiah, query pencarian/filter, parsing token login, error 404, dan fallback
profil `/api/user`.

### Uji end-to-end Flutter Web ke backend nyata

Dijalankan pada `http://127.0.0.1:8080` dengan `API_BASE_URL` menunjuk server
Laravel `8000` (lewat proxy CORS sementara khusus pengujian, karena backend
belum punya `config/cors.php`):

| Alur | Hasil |
| --- | --- |
| Splash & layar login | Tampil dengan branding Pasar UMKM, validasi email/kata sandi berjalan ("Email wajib diisi", "Kata sandi wajib diisi"). |
| Mode jelajah | Berhasil masuk tanpa token. |
| Home | Menampilkan 7 produk asli, kategori Anyaman/Furnitur/Rotan, harga, stok, dan nama UMKM dari API. |
| Katalog | 7 produk dari API, filter kategori dan ketersediaan tampil. |
| Pencarian | Kata kunci `rotan` menyaring 7 → **3 produk** (Kursi Rotan, Lampu Rotan, Keranjang Rotan). |
| Filter kategori | Kategori `Anyaman` menyaring 7 → **4 produk** (termasuk "Lampu Bambu" yang tidak muncul di daftar awal). |
| Detail produk | "Kursi Rotan" menampilkan Rp 350.000, stok 16, berat 4 kg, deskripsi, dan UMKM "Anyaman Bambu Sari" dari API. |
| Keranjang | Menampilkan status "belum tersedia" dengan alasan backend, tanpa data palsu. |
| Pesanan | Menampilkan status "belum tersedia" dengan alasan backend, tanpa data palsu. |
| Profil | Mode Jelajah, token "Belum ada sesi", API Laravel, dan status katalog terhubung tampil benar. |

Catatan: pengiriman form login lewat browser otomatis tidak dapat diandalkan
karena input tersembunyi Flutter Web tidak tersinkron dengan controller saat
diisi oleh alat otomasi. Kontrak login, pesan error 404/401/422, dan fallback
profil sudah diuji lewat unit test; endpoint backend tetap 404 sebagaimana
dicatat di [`API_INTEGRATION.md`](API_INTEGRATION.md).

## Fitur yang Belum Tersedia dan Alasannya

1. **Login token** — endpoint belum terdaftar di backend. Client sudah siap
   terhadap kontrak `/api/auth/login`; lihat langkah perbaikan di
   `API_INTEGRATION.md`.
2. **Keranjang** — controller dan route hanya tersedia sebagai route web
   (`web` + `auth` + CSRF), bukan API token. Tidak ada data keranjang lokal
   palsu.
3. **Pesanan** — route web `/pesanan-saya` memakai sesi. Belum ada endpoint API
   untuk membaca pesanan induk/sub-pesanan dari mobile.
4. **Checkout/pembayaran** — masih berupa form web dan webhook Midtrans. Tidak
   diimplementasikan di mobile untuk menghindari transaksi palsu.
5. **CORS web** — belum ada `config/cors.php` di backend.

## Keamanan

- Kata sandi tidak pernah disimpan.
- Token tidak di-hardcode dan disimpan melalui `flutter_secure_storage`.
- Tidak ada kredensial database di aplikasi.
- Flutter tidak mengakses MySQL langsung; semua data melalui Laravel API.
- Endpoint yang membutuhkan autentikasi memakai `Authorization: Bearer`.
- Data contoh/dummy tidak dipakai sebagai sumber utama.
- Log debug tidak mencetak token atau kata sandi.

## Perintah Menjalankan

```bash
# Terminal 1 — Laravel
cd "D:\MOBILE(inter)\marketplace-umkm-multi-client"
php artisan serve --host=0.0.0.0 --port=8000

# Terminal 2 — Flutter (Android Emulator)
cd "D:\MOBILE(inter)\mobile-rinjani-rental-guide"
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

# HP fisik
flutter run --dart-define=API_BASE_URL=http://<IP-LAN>:8000/api
```


## Backend integrasi UAS terbaru
Aplikasi diarahkan ke backend Node.js + Express (JWT), bukan Laravel Sanctum.
Lihat `../backend-express/README.md` untuk konfigurasi server dan database.
Atur URL saat menjalankan:
- Android Emulator: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`
- Browser/Desktop: `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api`

Catatan: Website Laravel tidak diubah. Integrasi Website sebagai REST API client masih merupakan pekerjaan terpisah.
