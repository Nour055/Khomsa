import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/catalog_page.dart';
import '../models/category.dart';
import '../models/governorate.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/api_state_message.dart';
import '../widgets/product_grid.dart';

class ShopScreen extends StatefulWidget {
  final int? initialGovernorateId;
  final int? initialCategoryId;
  final ValueChanged<Product> onOpenProduct;

  const ShopScreen({
    super.key,
    this.initialGovernorateId,
    this.initialCategoryId,
    required this.onOpenProduct,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();
  final _minimumPriceController = TextEditingController();
  final _maximumPriceController = TextEditingController();
  late Future<List<Category>> _categories;
  late Future<List<Governorate>> _governorates;
  late Future<CatalogPage> _products;

  int? _categoryId;
  int? _governorateId;
  bool _onlyAvailable = false;
  String _sort = 'newest';
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
    _governorateId = widget.initialGovernorateId;
    _categories = _api.getCategories();
    _governorates = _api.getGovernorates();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minimumPriceController.dispose();
    _maximumPriceController.dispose();
    super.dispose();
  }

  void _loadProducts() {
    _products = _api.getProducts(
      search: _searchController.text,
      governorateId: _governorateId,
      categoryId: _categoryId,
      minimumPrice: _parsePrice(_minimumPriceController.text),
      maximumPrice: _parsePrice(_maximumPriceController.text),
      available: _onlyAvailable ? true : null,
      sort: _sort,
      page: _page,
      size: 8,
    );
  }

  double? _parsePrice(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    return normalized.isEmpty ? null : double.tryParse(normalized);
  }

  void _applyFilters() {
    final minimumPrice = _parsePrice(_minimumPriceController.text);
    final maximumPrice = _parsePrice(_maximumPriceController.text);
    final invalidMinimum =
        _minimumPriceController.text.trim().isNotEmpty && minimumPrice == null;
    final invalidMaximum =
        _maximumPriceController.text.trim().isNotEmpty && maximumPrice == null;
    if (invalidMinimum || invalidMaximum) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisis un montant valide.')),
      );
      return;
    }
    if (minimumPrice != null &&
        maximumPrice != null &&
        minimumPrice > maximumPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le prix minimum doit être inférieur au prix maximum.'),
        ),
      );
      return;
    }
    setState(() {
      _page = 0;
      _loadProducts();
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _minimumPriceController.clear();
      _maximumPriceController.clear();
      _categoryId = null;
      _governorateId = null;
      _onlyAvailable = false;
      _sort = 'newest';
      _page = 0;
      _loadProducts();
    });
  }

  void _retry() {
    setState(() {
      _categories = _api.getCategories();
      _governorates = _api.getGovernorates();
      _loadProducts();
    });
  }

  void _changePage(int nextPage) {
    setState(() {
      _page = nextPage;
      _loadProducts();
    });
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
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Text(
                      'ARTISANAT TUNISIEN',
                      style: TextStyle(
                        color: AppColors.terracotta,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'La boutique',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Recherche des créations par nom, région, catégorie ou budget.',
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _applyFilters(),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un produit ou un savoir-faire…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Lancer la recherche',
                          onPressed: _applyFilters,
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildFilters(),
                    const SizedBox(height: 18),
                    _buildResults(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.tune_rounded, color: AppColors.ink),
        title: const Text('Filtres et tri'),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          _buildCategoryDropdown(),
          const SizedBox(height: 10),
          _buildGovernorateDropdown(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minimumPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Prix minimum'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _maximumPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Prix maximum'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _buildSortDropdown(),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _onlyAvailable,
            title: const Text('Afficher seulement les produits disponibles'),
            onChanged: (value) =>
                setState(() => _onlyAvailable = value ?? false),
          ),
          Row(
            children: [
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Effacer'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _applyFilters,
                icon: const Icon(Icons.filter_alt_outlined),
                label: const Text('Appliquer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return FutureBuilder<List<Category>>(
      future: _categories,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Catégories indisponibles : ${snapshot.error}');
        }
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        return DropdownButtonFormField<int?>(
          key: ValueKey('category-$_categoryId'),
          initialValue: _categoryId,
          decoration: const InputDecoration(labelText: 'Catégorie'),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Toutes les catégories'),
            ),
            ...snapshot.data!.map(
              (category) => DropdownMenuItem<int?>(
                value: category.id,
                child: Text(category.name),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _categoryId = value),
        );
      },
    );
  }

  Widget _buildGovernorateDropdown() {
    return FutureBuilder<List<Governorate>>(
      future: _governorates,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Gouvernorats indisponibles : ${snapshot.error}');
        }
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        return DropdownButtonFormField<int?>(
          key: ValueKey('governorate-$_governorateId'),
          initialValue: _governorateId,
          decoration: const InputDecoration(labelText: 'Gouvernorat'),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Tous les gouvernorats'),
            ),
            ...snapshot.data!.map(
              (governorate) => DropdownMenuItem<int?>(
                value: governorate.id,
                child: Text(governorate.name),
              ),
            ),
          ],
          onChanged: (value) => setState(() => _governorateId = value),
        );
      },
    );
  }

  Widget _buildSortDropdown() {
    const labels = {
      'newest': 'Nouveautés',
      'popular': 'Popularité',
      'price_asc': 'Prix croissant',
      'price_desc': 'Prix décroissant',
    };
    return DropdownButtonFormField<String>(
      key: ValueKey('sort-$_sort'),
      initialValue: _sort,
      decoration: const InputDecoration(labelText: 'Trier par'),
      items: labels.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          _sort = value;
          _page = 0;
          _loadProducts();
        });
      },
    );
  }

  Widget _buildResults() {
    return FutureBuilder<CatalogPage>(
      future: _products,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ApiStateMessage(
            message: snapshot.error.toString(),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final result = snapshot.data!;
        if (result.products.isEmpty) {
          return const ApiStateMessage(
            message: 'Aucun produit ne correspond à ces filtres.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${result.totalElements} produit(s)',
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ProductGrid(
              products: result.products,
              onProductTap: widget.onOpenProduct,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                  onPressed: result.page > 0
                      ? () => _changePage(result.page - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'Page précédente',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'Page ${result.page + 1} sur ${result.totalPages}',
                  ),
                ),
                IconButton.outlined(
                  onPressed: result.page + 1 < result.totalPages
                      ? () => _changePage(result.page + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: 'Page suivante',
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
