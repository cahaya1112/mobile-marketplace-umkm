import 'package:flutter/material.dart';

import '../../core/utils/category_icon.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../models/product_category.dart';
import '../../providers/auth_controller.dart';
import '../../providers/home_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_view.dart';
import '../product/product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.authController,
    required this.controller,
    required this.catalogRepository,
    required this.onOpenProfile,
    required this.onOpenCatalog,
    required this.onOpenCart,
  });

  final AuthController authController;
  final HomeController controller;
  final CatalogRepository catalogRepository;
  final VoidCallback onOpenProfile;
  final void Function(int? categoryId) onOpenCatalog;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: AnimatedBuilder(
        animation: Listenable.merge([authController, controller]),
        builder: (context, _) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _header(context)),
                SliverToBoxAdapter(child: _hero(context)),
                SliverToBoxAdapter(child: _categories(context)),
                SliverToBoxAdapter(child: _products(context)),
                SliverToBoxAdapter(child: _supportCard(context)),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    final user = authController.session?.user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(size: 42),
              const Spacer(),
              _iconButton(
                icon: Icons.shopping_bag_outlined,
                onTap: onOpenCart,
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onOpenProfile,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: user == null ? AppColors.cream : AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.lineStrong),
                  ),
                  child: user == null
                      ? const Icon(
                          Icons.person_outline_rounded,
                          size: 21,
                          color: AppColors.primary,
                        )
                      : Text(
                          user.initials,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            user == null ? 'Halo, Sobat UMKM' : 'Halo, ${user.firstName}',
            style: const TextStyle(
              fontSize: 25,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Temukan produk lokal pilihan dari UMKM Indonesia.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => onOpenCatalog(null),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.inkFaint,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Cari anyaman, furnitur, rotan...',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.inkFaint,
                      ),
                    ),
                  ),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 20, color: AppColors.inkBody),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -42,
              child: _circle(150, Colors.white.withValues(alpha: 0.08)),
            ),
            Positioned(
              right: 24,
              bottom: -56,
              child: _circle(130, AppColors.secondary.withValues(alpha: 0.20)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Text(
                      'KURASI PRODUK LOKAL',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.cream,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Karya lokal,\nlayak di rumahmu.',
                    style: TextStyle(
                      fontSize: 27,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belanja langsung dari pengrajin dan pelaku UMKM, '
                    'tanpa perantara.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.55,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 42,
                    child: FilledButton(
                      onPressed: () => onOpenCatalog(null),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.cream,
                        foregroundColor: AppColors.primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Jelajahi Katalog',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categories(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              title: 'Kategori',
              subtitle: 'Temukan produk sesuai kebutuhanmu',
            ),
          ),
          const SizedBox(height: 13),
          if (controller.categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: controller.isLoading
                  ? const SizedBox(
                      height: 42,
                      child: Center(
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                      ),
                    )
                  : InkWell(
                      onTap: controller.load,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 16,
                              color: AppColors.inkMuted,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Muat ulang kategori',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            )
          else
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  return _categoryItem(category);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryItem(ProductCategory category) {
    return InkWell(
      onTap: () => onOpenCatalog(category.id),
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(
                categoryIcon(category.name),
                size: 23,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.inkBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _products(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 27),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              title: 'Produk Terbaru',
              subtitle: controller.products.isEmpty
                  ? 'Produk dari UMKM aktif'
                  : '${controller.products.length} produk dari API marketplace',
              actionLabel: 'Lihat semua',
              onAction: () => onOpenCatalog(null),
            ),
          ),
          const SizedBox(height: 13),
          if (controller.isLoading && controller.products.isEmpty)
            const SizedBox(
              height: 150,
              child: StateView.loading(message: 'Mengambil produk dari server...'),
            )
          else if (controller.error != null && controller.products.isEmpty)
            SizedBox(
              height: 260,
              child: StateView(
                icon: Icons.cloud_off_rounded,
                title: 'Gagal memuat produk',
                message: controller.error!,
                actionLabel: 'Coba lagi',
                onAction: controller.load,
              ),
            )
          else if (controller.products.isEmpty)
            const SizedBox(
              height: 200,
              child: StateView(
                icon: Icons.inventory_2_outlined,
                title: 'Belum ada produk',
                message: 'UMKM belum menambahkan produk ke katalog.',
              ),
            )
          else
            SizedBox(
              height: 260,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.products.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final product = controller.products[index];
                  return ProductCard(
                    width: 168,
                    product: product,
                    onTap: () => openProductDetail(
                      context,
                      catalogRepository,
                      product.id,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _supportCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.handshake_outlined,
                size: 21,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dukung usaha lokal',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Setiap pembelian membantu pengrajin dan UMKM terus berkarya.',
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.45,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
