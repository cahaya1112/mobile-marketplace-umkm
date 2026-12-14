# Integrasi API Flutter

Aplikasi ini dikonfigurasi untuk memakai backend Node.js + Express pada port 3000.

Base URL:
- Android emulator: `http://10.0.2.2:3000/api`
- Browser/desktop: `http://127.0.0.1:3000/api`
- HP fisik: gunakan IP LAN komputer, misalnya `http://192.168.x.x:3000/api`

Override:
`flutter run --dart-define=API_BASE_URL=http://IP-KOMPUTER:3000/api`

Endpoint katalog:
- GET `/catalog/produk`
- GET `/catalog/produk/{id}`
- GET `/catalog/kategori`
- GET `/catalog/umkm/{id}`

Autentikasi JWT:
- POST `/auth/login`
- GET `/auth/me`
- POST `/auth/logout`

Header untuk endpoint terlindungi:
`Authorization: Bearer <JWT>`

Catatan: layar Keranjang dan Pesanan pada aplikasi Flutter asal belum diimplementasikan; backend Express sudah menyediakan endpoint awal untuk keranjang dan riwayat pesanan. Checkout dan CRUD produk/admin masih perlu dikerjakan. Website Laravel tidak diubah oleh paket ini.
