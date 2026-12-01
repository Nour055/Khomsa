import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/governorate.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import 'admin_dashboard_screen.dart';
import 'cart_screen.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'governorate_detail_screen.dart';
import 'home_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  int? _selectedGovernorateId;
  int? _selectedCategoryId;

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailScreen(product: product, onOpenCart: _openCart),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CartScreen(
          onContinueShopping: () {
            Navigator.of(context).pop();
            setState(() => _selectedIndex = 2);
          },
        ),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FavoritesScreen(
          onOpenProduct: _openProduct,
          onContinueShopping: () {
            Navigator.of(context).pop();
            setState(() => _selectedIndex = 2);
          },
        ),
      ),
    );
  }

  void _openGovernorate(Governorate governorate) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GovernorateDetailScreen(
          governorateId: governorate.id,
          onOpenProduct: _openProduct,
          onViewProducts: () {
            Navigator.of(context).pop();
            _openShop(governorateId: governorate.id);
          },
        ),
      ),
    );
  }

  void _openShop({int? governorateId, int? categoryId}) {
    setState(() {
      _selectedGovernorateId = governorateId;
      _selectedCategoryId = categoryId;
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (KhomsaStoreScope.of(context).isAdmin) {
      return const AdminDashboardScreen();
    }
    return Scaffold(
      backgroundColor: AppColors.sand,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            onExplore: () => setState(() => _selectedIndex = 1),
            onOpenShop: () => _openShop(),
            onOpenCart: _openCart,
            onOpenFavorites: _openFavorites,
            onOpenCategory: (categoryId) => _openShop(categoryId: categoryId),
            onOpenProduct: _openProduct,
          ),
          ExploreScreen(onGovernorateTap: _openGovernorate),
          ShopScreen(
            key: ValueKey('$_selectedGovernorateId-$_selectedCategoryId'),
            initialGovernorateId: _selectedGovernorateId,
            initialCategoryId: _selectedCategoryId,
            onOpenProduct: _openProduct,
          ),
          FavoritesScreen(
            onOpenProduct: _openProduct,
            onContinueShopping: () => setState(() => _selectedIndex = 2),
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Explorer',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Boutique',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
