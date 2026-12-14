import 'package:flutter/material.dart';

import '../../data/repositories/catalog_repository.dart';
import '../../providers/catalog_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_view.dart';
import '../product/product_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.controller,
    required this.catalogRepository,
  });

  final CatalogController controller;
  final CatalogRepository catalogRepository;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.query;
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 420) {
      widget.controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ColoredBox(
      color: AppColors.canvas,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final controller = widget.controller;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Katalog',
                            style: TextStyle(
                              fontSize: 27,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Produk asli dari UMKM aktif di marketplace.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        controller.isLoading
                            ? 'Memuat'
                            : '${controller.total} produk',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: controller.setQuery,
                  onSubmitted: controller.submitQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama produk...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              controller.submitQuery('');
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              SizedBox(
                height: 37,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _FilterPill(
                      label: 'Semua',
                      selected: controller.categoryId == null,
                      onTap: () => controller.selectCategory(null),
                    ),
                    for (final category in controller.categories) ...[
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: category.name,
                        selected: controller.categoryId == category.id,
                        onTap: () => controller.selectCategory(category.id),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text(
                      'KETERSEDIAAN',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.inkFaint,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _SmallPill(
                              label: 'Semua',
                              selected: controller.availability == null,
                              onTap: () => controller.setAvailability(null),
                            ),
                            const SizedBox(width: 7),
                            _SmallPill(
                              label: 'Tersedia',
                              selected: controller.availability == 'tersedia',
                              onTap: () =>
                                  controller.setAvailability('tersedia'),
                            ),
                            const SizedBox(width: 7),
                            _SmallPill(
                              label: 'Habis',
                              selected: controller.availability == 'habis',
                              onTap: () => controller.setAvailability('habis'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _body(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context) {
    final controller = widget.controller;

    if (controller.isLoading && controller.products.isEmpty) {
      return const StateView.loading(
        message: 'Mengambil katalog dari Laravel...',
      );
    }

    if (controller.error != null && controller.products.isEmpty) {
      return StateView(
        icon: Icons.cloud_off_rounded,
        title: 'Katalog gagal dimuat',
        message: controller.error!,
        actionLabel: 'Coba lagi',
        onAction: controller.retry,
      );
    }

    if (controller.products.isEmpty) {
      final hasFilter = controller.query.isNotEmpty ||
          controller.categoryId != null ||
          controller.availability != null;
      return StateView(
        icon: Icons.search_off_rounded,
        title: 'Produk tidak ditemukan',
        message: hasFilter
            ? 'Coba kata kunci atau filter lain.'
            : 'Belum ada produk yang tampil di katalog.',
        actionLabel: hasFilter
            ? 'Reset filter'
            : null,
        onAction: hasFilter
            ? () {
                _searchController.clear();
                controller.submitQuery('');
                controller.selectCategory(null);
                controller.setAvailability(null);
              }
            : null,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: controller.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final horizontal = width >= 700 ? 28.0 : 20.0;

          return CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 13,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.61,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = controller.products[index];
                      return ProductCard(
                        product: product,
                        onTap: () => openProductDetail(
                          context,
                          widget.catalogRepository,
                          product.id,
                        ),
                      );
                    },
                    childCount: controller.products.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _footer(controller)),
            ],
          );
        },
      ),
    );
  }

  Widget _footer(CatalogController controller) {
    if (controller.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 22),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      );
    }

    if (controller.error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Column(
          children: [
            Text(
              controller.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: controller.refresh,
              child: const Text('Muat ulang'),
            ),
          ],
        ),
      );
    }

    if (!controller.hasMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        child: Text(
          'Semua produk sudah ditampilkan (${controller.total}).',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            color: AppColors.inkFaint,
          ),
        ),
      );
    }

    return const SizedBox(height: 24);
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.inkBody,
          ),
        ),
      ),
    );
  }
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.ink : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}
