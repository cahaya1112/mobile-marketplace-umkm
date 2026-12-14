import 'package:flutter/material.dart';

import '../data/repositories/catalog_repository.dart';
import '../providers/auth_controller.dart';
import '../providers/catalog_controller.dart';
import '../providers/home_controller.dart';
import '../theme/app_colors.dart';
import 'cart/cart_screen.dart';
import 'catalog/catalog_screen.dart';
import 'home/home_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.authController,
    required this.catalogRepository,
  });

  final AuthController authController;
  final CatalogRepository catalogRepository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final HomeController _homeController;
  late final CatalogController _catalogController;

  int _index = 0;

  @override
  void initState() {
    super.initState();
    _homeController = HomeController(repository: widget.catalogRepository);
    _catalogController = CatalogController(
      repository: widget.catalogRepository,
    );
    _homeController.load();
    _catalogController.initialize();
  }

  @override
  void dispose() {
    _homeController.dispose();
    _catalogController.dispose();
    super.dispose();
  }

  void _openCatalog([int? categoryId]) {
    _catalogController.selectCategory(categoryId);
    setState(() => _index = 1);
  }

  void _openCart() => setState(() => _index = 2);

  void _openProfile() => setState(() => _index = 4);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _index != 0) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: [
              HomeScreen(
                authController: widget.authController,
                controller: _homeController,
                catalogRepository: widget.catalogRepository,
                onOpenProfile: _openProfile,
                onOpenCatalog: _openCatalog,
                onOpenCart: _openCart,
              ),
              CatalogScreen(
                controller: _catalogController,
                catalogRepository: widget.catalogRepository,
              ),
              CartScreen(
                onExploreCatalog: () => _openCatalog(null),
              ),
              OrdersScreen(
                onExploreCatalog: () => _openCatalog(null),
              ),
              ProfileScreen(authController: widget.authController),
            ],
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'Katalog',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag_rounded),
                label: 'Keranjang',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Pesanan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
