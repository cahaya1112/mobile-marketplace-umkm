CREATE TABLE `pengguna` (
  `id_pengguna` int PRIMARY KEY AUTO_INCREMENT,
  `nama` varchar(255),
  `email` varchar(255) UNIQUE,
  `kata_sandi` varchar(255),
  `peran` enum COMMENT 'SUPER_ADMIN, ADMIN_UMKM, PEMBELI',
  `nomor_telepon` varchar(255)
);

CREATE TABLE `umkm` (
  `id_umkm` int PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int UNIQUE COMMENT 'satu UMKM hanya satu Admin UMKM',
  `nama` varchar(255),
  `deskripsi` text,
  `alamat` varchar(255),
  `id_wilayah_asal` varchar(255) COMMENT 'ID wilayah asal dari API ongkir',
  `kontak` varchar(255),
  `gambar_logo` varchar(255),
  `status` enum COMMENT 'AKTIF, NONAKTIF'
);

CREATE TABLE `alamat_pembeli` (
  `id_alamat` int PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int,
  `nama_penerima` varchar(255),
  `nomor_telepon` varchar(255),
  `alamat_lengkap` varchar(255),
  `id_wilayah_tujuan` varchar(255) COMMENT 'ID wilayah tujuan dari API ongkir',
  `kode_pos` varchar(255)
);

CREATE TABLE `kategori` (
  `id_kategori` int PRIMARY KEY AUTO_INCREMENT,
  `nama` varchar(255)
);

CREATE TABLE `produk` (
  `id_produk` int PRIMARY KEY AUTO_INCREMENT,
  `id_umkm` int,
  `id_kategori` int,
  `nama` varchar(255),
  `deskripsi` text,
  `harga_retail` int COMMENT 'harga tampil di aplikasi = harga yang harus dibayar pembeli; boleh berubah sewaktu-waktu',
  `berat_gram` int COMMENT 'untuk hitung ongkir',
  `gambar` varchar(255)
);

CREATE TABLE `stok` (
  `id_stok` int PRIMARY KEY AUTO_INCREMENT,
  `id_produk` int,
  `jumlah_stok` int COMMENT 'dikurangi saat checkout (ada COD); dikembalikan jika sub-pesanan DIBATALKAN atau pembayaran gateway kedaluwarsa',
  `batas_minimum` int COMMENT 'ambang stok menipis, diisi Admin UMKM, mis. 5'
);

CREATE TABLE `keranjang` (
  `id_keranjang` int PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int
);

CREATE TABLE `keranjang_item` (
  `id_keranjang_item` int PRIMARY KEY AUTO_INCREMENT,
  `id_keranjang` int,
  `id_produk` int,
  `jumlah` int
);

CREATE TABLE `permintaan_custom` (
  `id_custom` int PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int COMMENT 'pembeli pengaju',
  `id_produk` int COMMENT 'produk yang di-custom; dari sini UMKM penerima diketahui',
  `id_keranjang_item` int COMMENT 'terisi jika diajukan dari menu keranjang, atau setelah produk dari halaman produk dimasukkan ke keranjang',
  `berat_gram` int,
  `spesifikasi` text,
  `harga_custom` int,
  `status_custom` enum COMMENT 'PENDING, DISETUJUI, DITOLAK',
  `catatan_umkm` text
);

CREATE TABLE `pesanan` (
  `id_pesanan` int PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int,
  `id_alamat` int,
  `kode_pesanan` varchar(255) UNIQUE,
  `tanggal_pesanan` datetime
);

CREATE TABLE `sub_pesanan` (
  `id_sub_pesanan` int PRIMARY KEY AUTO_INCREMENT,
  `id_pesanan` int,
  `id_umkm` int,
  `status_sub_pesanan` enum COMMENT 'MENUNGGU_PEMBAYARAN (khusus gateway), DIPROSES, DIKIRIM, SELESAI (ditandai Admin UMKM), DIBATALKAN. COD langsung DIPROSES saat checkout',
  `kurir_kode` varchar(255) COMMENT 'snapshot API ongkir, mis. jne, pos, tiki',
  `kurir_layanan` varchar(255) COMMENT 'snapshot API ongkir, mis. REG, YES',
  `estimasi_pengiriman` varchar(255) COMMENT 'snapshot etd',
  `biaya_pengiriman` int COMMENT 'snapshot cost',
  `nomor_resi` varchar(255) COMMENT 'diisi UMKM saat dikirim',
  `dibuat_pada` datetime
);

CREATE TABLE `detail_pesanan` (
  `id_detail_pesanan` int PRIMARY KEY AUTO_INCREMENT,
  `id_sub_pesanan` int,
  `id_produk` int,
  `id_custom` int COMMENT 'null di Tahap 1',
  `harga_retail` int COMMENT 'snapshot produk.harga_retail saat checkout',
  `harga_custom` int COMMENT 'null di Tahap 1',
  `jumlah` int
);

CREATE TABLE `pembayaran` (
  `id_pembayaran` int PRIMARY KEY AUTO_INCREMENT,
  `id_sub_pesanan` int,
  `order_id_gateway` varchar(255) UNIQUE COMMENT 'order id ke gateway; null jika COD',
  `id_transaksi_gateway` varchar(255) COMMENT 'id transaksi dari gateway; null jika COD',
  `metode_pembayaran` enum COMMENT 'COD atau tipe pembayaran dari gateway',
  `jumlah_bayar` int COMMENT 'nominal tagihan (snapshot)',
  `status_pembayaran` enum COMMENT 'PENDING, PAID, FAILED, EXPIRED. COD: PENDING sampai Admin UMKM menandai SELESAI, lalu PAID',
  `token_pembayaran` varchar(255) COMMENT 'token / redirect url',
  `payload_notifikasi` json COMMENT 'raw webhook',
  `expired_at` datetime,
  `waktu_bayar` datetime COMMENT 'kosong sampai lunas; COD diisi saat Admin UMKM menandai SELESAI'
);

CREATE TABLE `retur` (
  `id_retur` int PRIMARY KEY AUTO_INCREMENT,
  `id_detail_pesanan` int,
  `jumlah` int COMMENT 'jumlah unit yang diretur (retur sebagian); tidak boleh melebihi detail_pesanan.jumlah, total semua retur item yang sama juga tidak boleh melebihi jumlah dibeli',
  `alasan` text,
  `jenis_retur` varchar(255) COMMENT 'REFUND, GANTI_BARANG',
  `status_retur` varchar(255) COMMENT 'DIAJUKAN, DISETUJUI, DITOLAK, BARANG_DIKIRIM, BARANG_DITERIMA, DIPROSES, SELESAI',
  `bukti_gambar` varchar(255),
  `kurir_retur` varchar(255) COMMENT 'kurir pengiriman balik oleh pembeli',
  `nomor_resi_retur` varchar(255) COMMENT 'resi pengiriman balik',
  `kurir_barang_pengganti` varchar(255) COMMENT 'kurir barang pengganti (khusus GANTI_BARANG)',
  `nomor_resi_barang_pengganti` varchar(255) COMMENT 'resi barang pengganti dari UMKM',
  `catatan_umkm` text,
  `waktu_diajukan` datetime
);

CREATE TABLE `pengembalian_dana` (
  `id_pengembalian` int PRIMARY KEY AUTO_INCREMENT,
  `id_retur` int,
  `id_pembayaran` int COMMENT 'transaksi yang direfund',
  `jumlah_pengembalian` int,
  `alasan` text,
  `id_refund_gateway` varchar(255) COMMENT 'null jika refund COD manual',
  `status_pengembalian` varchar(255) COMMENT 'ikuti status gateway; COD dicatat manual',
  `payload_respons` json,
  `waktu_pengembalian` datetime
);

CREATE TABLE `audit_logs` (
  `id_audit` bigint PRIMARY KEY AUTO_INCREMENT,
  `id_pengguna` int,
  `peran` varchar(255) COMMENT 'snapshot role saat aksi',
  `id_umkm` int,
  `aksi` varchar(255),
  `nama_entitas` varchar(255),
  `id_entitas` int,
  `data_sebelum` json,
  `data_sesudah` json,
  `ip_address` varchar(255),
  `dibuat_pada` datetime
);

ALTER TABLE `pengguna` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `umkm` (`id_pengguna`);

ALTER TABLE `alamat_pembeli` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`);

ALTER TABLE `pengguna` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `keranjang` (`id_pengguna`);

ALTER TABLE `pesanan` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`);

ALTER TABLE `produk` ADD FOREIGN KEY (`id_umkm`) REFERENCES `umkm` (`id_umkm`);

ALTER TABLE `produk` ADD FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`);

ALTER TABLE `produk` ADD FOREIGN KEY (`id_produk`) REFERENCES `stok` (`id_produk`);

ALTER TABLE `keranjang_item` ADD FOREIGN KEY (`id_keranjang`) REFERENCES `keranjang` (`id_keranjang`);

ALTER TABLE `keranjang_item` ADD FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`);

ALTER TABLE `permintaan_custom` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`);

ALTER TABLE `permintaan_custom` ADD FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`);

ALTER TABLE `keranjang_item` ADD FOREIGN KEY (`id_keranjang_item`) REFERENCES `permintaan_custom` (`id_keranjang_item`);

ALTER TABLE `pesanan` ADD FOREIGN KEY (`id_alamat`) REFERENCES `alamat_pembeli` (`id_alamat`);

ALTER TABLE `sub_pesanan` ADD FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`);

ALTER TABLE `sub_pesanan` ADD FOREIGN KEY (`id_umkm`) REFERENCES `umkm` (`id_umkm`);

ALTER TABLE `detail_pesanan` ADD FOREIGN KEY (`id_sub_pesanan`) REFERENCES `sub_pesanan` (`id_sub_pesanan`);

ALTER TABLE `detail_pesanan` ADD FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`);

ALTER TABLE `permintaan_custom` ADD FOREIGN KEY (`id_custom`) REFERENCES `detail_pesanan` (`id_custom`);

ALTER TABLE `pembayaran` ADD FOREIGN KEY (`id_sub_pesanan`) REFERENCES `sub_pesanan` (`id_sub_pesanan`);

ALTER TABLE `retur` ADD FOREIGN KEY (`id_detail_pesanan`) REFERENCES `detail_pesanan` (`id_detail_pesanan`);

ALTER TABLE `retur` ADD FOREIGN KEY (`id_retur`) REFERENCES `pengembalian_dana` (`id_retur`);

ALTER TABLE `pengembalian_dana` ADD FOREIGN KEY (`id_pembayaran`) REFERENCES `pembayaran` (`id_pembayaran`);

ALTER TABLE `audit_logs` ADD FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`);

ALTER TABLE `audit_logs` ADD FOREIGN KEY (`id_umkm`) REFERENCES `umkm` (`id_umkm`);
