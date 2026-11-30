import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/network/api_exception.dart';
import '../../core/utils/currency.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../models/product.dart';
import '../../models/store.dart';
import '../../theme/app_colors.dart';
import '../../widgets/product_image.dart';
import '../../widgets/state_view.dart';

Future<void> openProductDetail(
  BuildContext context,
  CatalogRepository repository,
  int productId,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailScreen(
        repository: repository,
        productId: productId,
      ),
    ),
  );
}

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.repository,
    required this.productId,
  });

  final CatalogRepository repository;
  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product = await widget.repository.getProduct(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = product;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Detail produk tidak dapat dimuat.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('Detail Produk')),
        body: const StateView.loading(message: 'Mengambil detail produk...'),
      );
    }

    final product = _product;
    if (product == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('Detail Produk')),
        body: StateView(
          icon: Icons.error_outline_rounded,
          title: 'Produk tidak dapat ditampilkan',
          message: _error ?? 'Data produk tidak ditemukan.',
          actionLabel: 'Coba lagi',
          onAction: _load,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.canvas,
            surfaceTintColor: Colors.transparent,
            leadingWidth: 62,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
              child: _CircleIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(url: product.image),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 70,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.canvas.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _content(product)),
        ],
      ),
      bottomNavigationBar: _bottomBar(product),
    );
  }

  Widget _content(Product product) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (product.category != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    product.category!.name,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: product.available
                      ? AppColors.successSoft
                      : AppColors.dangerSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: product.available
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      product.available ? product.stockLabel : 'Stok habis',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: product.available
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            formatRupiah(product.price),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _MetaChip(
                icon: Icons.scale_outlined,
                label: _weightLabel(product.weightGram),
              ),
              const SizedBox(width: 8),
              _MetaChip(
                icon: Icons.inventory_2_outlined,
                label: 'Stok ${product.stock}',
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi Produk',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            product.description?.trim().isNotEmpty == true
                ? product.description!
                : 'UMKM belum menambahkan deskripsi untuk produk ini.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.inkBody,
            ),
          ),
          const SizedBox(height: 22),
          if (product.store != null) _storeCard(product.store!),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.secondary),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: AppColors.inkBody,
                  ),
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Pemesanan langsung dari aplikasi belum tersedia karena '
                    'API keranjang dan checkout backend masih berupa route web. '
                    'Silakan lanjutkan transaksi melalui marketplace web.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.55,
                      color: AppColors.inkBody,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _storeCard(StoreSummary store) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              size: 23,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DIJUAL OLEH',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppColors.inkFaint,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  store.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showStore(store.id),
            child: const Text('Lihat toko'),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(Product product) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HARGA RETAIL',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.inkFaint,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(product.price),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed:
                    product.store == null ? null : () => _showStore(product.store!.id),
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: const Text('Lihat Profil UMKM'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showStore(int storeId) async {
    final future = widget.repository.getStore(storeId);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return FutureBuilder<StoreDetail>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 250,
                child: StateView.loading(message: 'Mengambil profil UMKM...'),
              );
            }

            if (snapshot.hasError || snapshot.data == null) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error! as ApiException).message
                  : 'Profil UMKM tidak dapat dimuat.';
              return SizedBox(
                height: 290,
                child: StateView(
                  icon: Icons.store_mall_directory_outlined,
                  title: 'Profil UMKM gagal dimuat',
                  message: message,
                ),
              );
            }

            final store = snapshot.data!;
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            size: 27,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${store.productCount} produk di katalog',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (store.description != null) ...[
                      const SizedBox(height: 18),
                      Text(
                        store.description!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.65,
                          color: AppColors.inkBody,
                        ),
                      ),
                    ],
                    if (store.address != null) ...[
                      const SizedBox(height: 14),
                      _StoreLine(
                        icon: Icons.location_on_outlined,
                        text: store.address!,
                      ),
                    ],
                    if (store.contact != null) ...[
                      const SizedBox(height: 8),
                      _StoreLine(
                        icon: Icons.phone_outlined,
                        text: store.contact!,
                        onCopy: () async {
                          await Clipboard.setData(
                            ClipboardData(text: store.contact!),
                          );
                          if (!sheetContext.mounted) return;
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text('Kontak UMKM disalin.'),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _weightLabel(int grams) {
    if (grams <= 0) return 'Berat belum diisi';
    if (grams >= 1000) {
      final kg = grams / 1000;
      final label = kg == kg.roundToDouble()
          ? kg.toStringAsFixed(0)
          : kg.toStringAsFixed(1);
      return '$label kg';
    }
    return '$grams gram';
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.inkMuted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkBody,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreLine extends StatelessWidget {
  const _StoreLine({required this.icon, required this.text, this.onCopy});

  final IconData icon;
  final String text;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.inkMuted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.inkBody,
            ),
          ),
        ),
        if (onCopy != null)
          TextButton(
            onPressed: onCopy,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: const Text('Salin'),
          ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Icon(icon, size: 21, color: AppColors.ink),
      ),
    );
  }
}
