# API Integration — Pasar UMKM Mobile

Dokumen ini disusun dari **source Laravel yang benar-benar diperiksa** di
`D:\MOBILE(inter)\marketplace-umkm-multi-client`, bukan dari asumsi.

Base URL aplikasi mobile: `http://<host>:8000/api` (dapat diganti dengan
`--dart-define=API_BASE_URL=...`).

## Ringkasan Endpoint

| Fitur | Method | Endpoint | Status |
| --- | --- | --- | --- |
| Login | `POST` | `/api/auth/login` | **Client siap; backend 404.** Route ada di `app/Modules/Auth/Routes/api.php`, tetapi `AuthServiceProvider` tidak terdaftar di `bootstrap/providers.php` dan `AuthController` belum menerbitkan token/`me`/`logout`. |
| Logout | `POST` | `/api/auth/logout` | **Client siap; backend 404.** Method controller belum ada. Logout lokal tetap berjalan (token dihapus aman). |
| Profil / validasi sesi | `GET` | `/api/auth/me` lalu fallback `/api/user` | **Fallback aktif & teruji** untuk `/api/user` (`auth:sanctum`). `/api/auth/me` belum tersedia. |
| Katalog | `GET` | `/api/catalog/produk` | **Aktif & teruji (HTTP 200).** |
| Pencarian katalog | `GET` | `/api/catalog/produk?q=...` | **Aktif & teruji.** |
| Filter kategori | `GET` | `/api/catalog/produk?kategori=<id>` | **Aktif & teruji.** |
| Filter ketersediaan | `GET` | `/api/catalog/produk?ketersediaan=tersedia\|habis` | **Aktif (source controller).** |
| Pagination | `GET` | `/api/catalog/produk?page=...&per_page=...` | **Aktif & teruji** (`meta.current_page`, `meta.last_page`, `meta.total`). |
| Detail produk | `GET` | `/api/catalog/produk/{id}` | **Aktif & teruji (HTTP 200).** |
| Kategori | `GET` | `/api/catalog/kategori` | **Aktif & teruji (HTTP 200).** |
| Profil UMKM | `GET` | `/api/catalog/umkm/{id}` | **Aktif & teruji (HTTP 200).** |
| Keranjang | `GET/POST/PATCH/DELETE` | `/keranjang`, `/keranjang/tambah/{id}`, `/keranjang/{id}` | **Tidak diimplementasikan.** Hanya route web (`web` + `auth` + CSRF), bukan API token. |
| Pesanan pembeli | `GET` | `/pesanan-saya`, `/pesanan-saya/{id}` | **Tidak diimplementasikan.** Hanya route web dengan sesi. |
| Checkout | `GET/POST` | `/checkout` | **Tidak diimplementasikan.** Hanya route web dengan sesi + CSRF. |
| Alamat pembeli | `GET/POST/PUT/DELETE` | `/alamat`, `/alamat/{id}` | **Tidak diimplementasikan.** Hanya route web dengan sesi + CSRF. |

## Kontrak Respons yang Dipakai

### 1. Katalog

`GET /api/catalog/produk?q=&kategori=&umkm=&ketersediaan=&per_page=&page=`

```json
{
  "data": [
    {
      "id_produk": 7,
      "nama": "Kursi Rotan",
      "deskripsi": "Kursi Rotan buatan tangan pengrajin lokal.",
      "harga_retail": 350000,
      "berat_gram": 4000,
      "gambar": null,
      "kategori": { "id_kategori": 2, "nama": "Furnitur" },
      "umkm": { "id_umkm": 1, "nama": "Anyaman Bambu Sari" },
      "stok": 16,
      "tersedia": true
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 4,
    "per_page": 12,
    "total": 7
  }
}
```

### 2. Detail Produk

`GET /api/catalog/produk/{id}` → `{ "data": { ...produk... } }`
atau HTTP 404 `{ "message": "Produk tidak ditemukan." }`.

### 3. Kategori

`GET /api/catalog/kategori`

```json
{
  "data": [
    { "id_kategori": 1, "nama": "Anyaman" },
    { "id_kategori": 2, "nama": "Furnitur" }
  ]
}
```

### 4. Profil UMKM

`GET /api/catalog/umkm/{id}`

```json
{
  "data": {
    "id_umkm": 1,
    "nama": "Anyaman Bambu Sari",
    "deskripsi": "Kerajinan anyaman bambu.",
    "alamat": "Kecamatan Kabat, Banyuwangi, Jawa Timur",
    "kontak": "081200000001",
    "logo": null,
    "jumlah_produk": 4
  }
}
```

### 5. Profil pengguna (fallback aktif)

`GET /api/user` dengan header `Authorization: Bearer <token>`

```json
{
  "id_pengguna": 4,
  "nama": "Customer Pembeli",
  "email": "customer@marketplace.com",
  "peran": "PEMBELI"
}
```

Aplikasi memetakan `id_pengguna/nama/peran` maupun `id/name/role` agar siap
untuk kontrak token yang mungkin ditambahkan backend.

## Endpoint Login yang Diharapkan Client

Client sudah memanggil kontrak yang tertulis di source
`app/Modules/Auth/Routes/api.php`:

```http
POST /api/auth/login
Content-Type: application/json
Accept: application/json

{ "email": "...", "password": "...", "device_name": "pasar-umkm-mobile" }
```

Parser client menerima beberapa bentuk respons umum:

```json
{ "token": "...", "user": { ... } }
```

atau

```json
{ "data": { "token": "...", "user": { ... } } }
```

Jika backend hanya mengembalikan token, client otomatis memanggil
`GET /api/auth/me` (fallback `GET /api/user`) untuk mengambil profil.

**Hasil pengujian saat ini:** `POST /api/auth/login` mengembalikan **HTTP 404**.
Karena itu aplikasi menampilkan pesan yang jelas dan menyediakan mode jelajah
katalog tanpa memalsukan sesi.

## Yang Perlu Dilengkapi Backend agar Login Aktif

Tanpa mengubah data atau fitur web yang sudah ada:

1. Daftarkan `App\Modules\Auth\Providers\AuthServiceProvider` di
   `bootstrap/providers.php`, dan pastikan provider memuat
   `app/Modules/Auth/Routes/api.php`.
2. Tambahkan method API di `AuthController`:
   - `loginApi`: validasi email/password, cocokkan `kata_sandi` (kolom password
     model `User`), lalu `$user->createToken('pasar-umkm-mobile')->plainTextToken`.
   - `meApi`: kembalikan `$request->user()`.
   - `logoutApi`: `$request->user()->currentAccessToken()->delete()`.
3. Pastikan `personal_access_tokens` sudah dimigrasikan (migration sudah ada).
4. Tambahkan CORS hanya jika Flutter Web akan dijalankan dari origin berbeda.
   Untuk Android/iOS tidak diperlukan.

## Catatan `openapi.yaml`

`openapi.yaml` memuat kontrak konseptual CRUD (`/api/produk`, `/api/pembeli`,
`/api/keranjang`, dan seterusnya), tetapi **tidak seluruhnya terdaftar** di
Laravel. `php artisan route:list --path=api` hanya menampilkan:

- `api/catalog/*` (aktif)
- `api/user` (aktif, Sanctum)
- `api/product` (stub lama, bukan sumber data katalog)
- `api/payments/midtrans/notification` (webhook pembayaran)

Aplikasi mobile memakai route yang benar-benar terdaftar dan teruji, bukan
daftar di `openapi.yaml`.
