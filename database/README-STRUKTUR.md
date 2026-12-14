# Catatan Database

Backend Express diarahkan ke database yang sama dengan Website Laravel: `db_umkm_marketplace`.

File `marketplace_schema_reference.sql.txt` hanya arsip skema yang diterima sebagai referensi. File tersebut sengaja tidak berekstensi `.sql` agar tidak terimpor secara tidak sengaja. Isinya belum valid sebagai skrip migrasi: beberapa kolom ENUM tidak memiliki daftar nilai dan beberapa foreign key perlu diperiksa ulang.

Jangan menjalankan CREATE, ALTER, DROP, atau import SQL pada database aktif untuk sekadar menghubungkan Express. Pastikan struktur tabel yang sudah ada terlebih dahulu.
