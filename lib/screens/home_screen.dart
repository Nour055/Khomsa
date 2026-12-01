import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/products_data.dart';
import '../models/product.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_tile.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _catalogKey = GlobalKey();
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<Product> get _visibleProducts {
    final search = _searchController.text.trim().toLowerCase();
    return products.where((product) {
      final matchesCategory =
          _selectedCategory == null || product.category == _selectedCategory;
      final matchesSearch =
          search.isEmpty ||
          product.title.toLowerCase().contains(search) ||
          product.description.toLowerCase().contains(search) ||
          product.origin.toLowerCase().contains(search);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _showCatalog() {
    setState(() {
      _searchController.clear();
      _selectedCategory = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _catalogKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _openProduct(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesList = categories(products);
    final visibleProducts = _visibleProducts;

    return Scaffold(
      body: SafeArea(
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
                      _buildSearchField(),
                      const SizedBox(height: 28),
                      _SectionTitle(
                        eyebrow: 'À VOTRE RYTHME',
                        title: 'Chercher une inspiration',
                        trailing: const Icon(Icons.tune_rounded),
                      ),
                      const SizedBox(height: 12),
                      _buildCategoryChips(categoriesList),
                      const SizedBox(height: 30),
                      KeyedSubtree(
                        key: _catalogKey,
                        child: _SectionTitle(
                          eyebrow: 'SÉLECTION KHOMSA',
                          title: 'Des histoires à découvrir',
                          trailing: TextButton(
                            onPressed: _showCatalog,
                            child: const Text('Tout voir'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (visibleProducts.isEmpty)
                        const _EmptySearch()
                      else
                        _buildProductGrid(visibleProducts),
                      const SizedBox(height: 24),
                      _buildCulturalNote(),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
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
        IconButton.filledTonal(
          tooltip: 'Rechercher un produit',
          onPressed: () => _searchFocus.requestFocus(),
          icon: const Icon(Icons.search_rounded),
        ),
      ],
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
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
                onPressed: _showCatalog,
                icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                label: const Text('Explorer la sélection'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF2E7D6),
                  foregroundColor: AppColors.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocus,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Un produit, une région, un savoir-faire…',
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }

  Widget _buildCategoryChips(List<String> values) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _categoryChip('Tout', null),
          for (final category in values) _categoryChip(category, category),
        ],
      ),
    );
  }

  Widget _categoryChip(String label, String? value) {
    final selected = _selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedCategory = value),
      ),
    );
  }

  Widget _buildProductGrid(List<Product> visibleProducts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 4
            : constraints.maxWidth >= 560
            ? 3
            : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleProducts.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.69,
          ),
          itemBuilder: (context, index) {
            final product = visibleProducts[index];
            return ProductTile(
              product: product,
              onTap: () => _openProduct(context, product),
            );
          },
        );
      },
    );
  }

  Widget _buildCulturalNote() {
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
              'Les articles affichés ici sont des exemples de démonstration. Leur prix et leur stock ne correspondent pas à une offre réelle.',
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
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text('Aucun produit ne correspond à cette recherche.'),
      ),
    );
  }
}
