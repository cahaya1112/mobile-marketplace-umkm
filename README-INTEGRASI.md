# Paket Integrasi Marketplace UMKM (bagian Mobile + Backend Express)

## Batas perubahan
- Folder `mobile-flutter/` adalah salinan proyek Flutter yang dikirim, dengan konfigurasi API diarahkan ke Express.
- Folder `backend-express/` adalah backend Node.js + Express terpisah yang menggunakan tabel Marketplace pada MySQL.
- Source code Website Laravel TIDAK disertakan dan TIDAK diubah.
- Paket ini belum mengubah Website Laravel menjadi Web Client REST API. Ketentuan tersebut masih memerlukan pekerjaan terpisah pada project Website, dan tidak boleh dianggap selesai.

## Arsitektur target
Flutter -> REST API Express -> MySQL Marketplace.
Website Laravel tetap seperti file asli yang dimiliki pengguna. Agar seluruh syarat tugas terpenuhi, pemilik Website perlu mengintegrasikannya ke API Express pada tahap berikutnya tanpa mengganti desain atau modul bisnis.

## Menjalankan backend
1. Pastikan MySQL berjalan.
2. Buat database yang sama dengan yang dipakai Website Laravel. Periksa nama DB pada `.env` Website sendiri; jangan mengimpor SQL ke database aktif tanpa backup.
3. Pastikan tabel yang dibutuhkan sudah tersedia pada database aktif. File `database/marketplace_schema_reference.sql.txt` adalah arsip referensi yang belum valid untuk diimpor; jangan jalankan sebagai SQL.
4. Masuk ke `backend-express/`, salin `.env.example` menjadi `.env`, lalu isi koneksi DB dan `JWT_SECRET` acak minimal 32 karakter.
5. Jalankan `npm install`, lalu `npm run dev`.
6. Periksa `http://127.0.0.1:3000/api/health`.

## Menjalankan Flutter
1. Buka folder `mobile-flutter/` di VS Code.
2. Jalankan `flutter pub get`.
3. Pastikan backend Express berjalan.
4. Untuk Android Emulator: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api`
5. Untuk browser/desktop: `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3000/api`
6. Untuk HP fisik, ganti alamat dengan IP LAN komputer dan jalankan dengan `--dart-define`.

## Autentikasi
- Login: `POST /api/auth/login`, body `{ "email": "...", "password": "..." }`.
- Token JWT dikirim pada header `Authorization: Bearer <token>`.
- Logout bersifat stateless; aplikasi harus menghapus token lokal. JWT yang sudah diterbitkan tetap valid sampai kedaluwarsa kecuali ditambahkan mekanisme blacklist/rotasi token.
- Akun lama dengan hash Laravel bcrypt dapat diverifikasi oleh `bcryptjs` selama format hash-nya bcrypt yang kompatibel.
- Jangan masukkan `.env` asli atau secret ke ZIP/Git.

## Endpoint yang tersedia pada backend Express
- Auth: register, login, me, logout.
- Katalog: daftar produk, detail produk, kategori, detail UMKM.
- Keranjang: baca, tambah item, ubah jumlah, hapus item.
- Pesanan: riwayat dan status pesanan.

## Status kelengkapan yang harus diketahui
Paket ini menyediakan API Express dan mengarahkan konfigurasi Flutter ke API tersebut. Namun layar Keranjang dan Pesanan pada Flutter asal masih berupa placeholder, checkout belum dibuat, dan operasi CRUD produk untuk Admin UMKM belum dibuat. Website Laravel belum dihubungkan ke Express karena pengguna secara eksplisit meminta agar source Website tidak disentuh. Oleh karena itu paket ini adalah dasar integrasi yang aman, bukan klaim bahwa semua persyaratan tugas sudah lulus.
