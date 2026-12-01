import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/catalog_page.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';
import '../widgets/api_state_message.dart';
import '../widgets/product_grid.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onExplore;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenFavorites;
  final ValueChanged<int> onOpenCategory;
  final ValueChanged<Product> onOpenProduct;

  const HomeScreen({
    super.key,
    required this.onExplore,
    required this.onOpenShop,
    required this.onOpenCart,
    required this.onOpenFavorites,
    required this.onOpenCategory,
    required this.onOpenProduct,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  late Future<List<Category>> _categories;
  late Future<CatalogPage> _featuredProducts;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  void _loadContent() {
    _categories = _api.getCategories();
    _featuredProducts = _api.getProducts(size: 4, sort: 'popular');
  }

  void _retry() {
    setState(_loadContent);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildBrandHeader(),
                    const SizedBox(height: 22),
                    _buildHero(),
                    const SizedBox(height: 28),
                    _SectionTitle(
                      eyebrow: 'À EXPLORER',
                      title: 'Un pays, 24 régions',
                      trailing: TextButton(
                        onPressed: widget.onExplore,
                        child: const Text('Découvrir'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCategoryShortcuts(),
                    const SizedBox(height: 28),
                    _SectionTitle(
                      eyebrow: 'SÉLECTION KHOMSA',
                      title: 'Des histoires à découvrir',
                      trailing: TextButton(
                        onPressed: widget.onOpenShop,
                        child: const Text('La boutique'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildFeaturedProducts(),
                    const SizedBox(height: 24),
                    _buildDemoNote(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    final store = KhomsaStoreScope.of(context);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.asset(
            'logo application.jpeg',
            width: 52,
            height: 52,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KHOMSA',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Le patrimoine tunisien à portée de main',
                style: TextStyle(color: AppColors.mutedInk, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Mes favoris',
          onPressed: widget.onOpenFavorites,
          icon: const Icon(Icons.favorite_border),
        ),
        Badge(
          isLabelVisible: store.articleCount > 0,
          label: Text(
            store.articleCount > 99 ? '99+' : '${store.articleCount}',
          ),
          child: IconButton.filledTonal(
            tooltip: 'Ouvrir mon panier',
            onPressed: widget.onOpenCart,
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.ink, Color(0xFF245D6D)],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -20,
              top: -34,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 18,
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'CULTURE · ARTISANAT · TRANSMISSION',
                    style: TextStyle(
                      color: Color(0xFFF0D5B2),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'La Tunisie\nse raconte\npar ses mains.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explorez les savoir-faire et les objets qui font vivre notre patrimoine.',
                  style: TextStyle(color: Color(0xFFE5ECE9), height: 1.45),
                ),
                const SizedBox(height: 20),
                FilledButton.tonalIcon(
                  onPressed: widget.onExplore,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Explorer les régions'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF2E7D6),
                    foregroundColor: AppColors.ink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryShortcuts() {
    return FutureBuilder<List<Category>>(
      future: _categories,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ApiStateMessage(
            message: snapshot.error.toString(),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: snapshot.data!
              .map(
                (category) => ActionChip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: Text(category.name),
                  onPressed: () => widget.onOpenCategory(category.id),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildFeaturedProducts() {
    return FutureBuilder<CatalogPage>(
      future: _featuredProducts,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ApiStateMessage(
            message: snapshot.error.toString(),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final products = snapshot.data!.products;
        if (products.isEmpty) {
          return const ApiStateMessage(
            message: 'Aucun produit n’est disponible pour le moment.',
          );
        }
        return ProductGrid(
          products: products,
          onProductTap: widget.onOpenProduct,
        );
      },
    );
  }

  Widget _buildDemoNote() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E5D8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.olive),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Certains contenus sont des exemples de démonstration. Ils sont signalés dans leur fiche et ne représentent pas une offre réelle.',
              style: TextStyle(color: AppColors.ink, height: 1.4, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;

  const _SectionTitle({
    required this.eyebrow,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: const TextStyle(
                  color: AppColors.terracotta,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
