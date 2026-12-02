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
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _applyFilters(),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un produit ou un savoir-faire…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? IconButton(
                                tooltip: 'Lancer la recherche',
                                onPressed: _applyFilters,
                                icon: const Icon(Icons.arrow_forward_rounded),
                              )
                            : IconButton(
                                tooltip: 'Effacer la recherche et les filtres',
                                onPressed: _resetSearch,
                                icon: const Icon(Icons.close_rounded),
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

  void _resetSearch() {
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

  Widget _buildFilters() {
    final activeFilterCount = [
      _categoryId,
      _governorateId,
      _minimumPriceController.text.isNotEmpty ? true : null,
      _maximumPriceController.text.isNotEmpty ? true : null,
      _onlyAvailable ? true : null,
    ].where((value) => value != null).length;
    const sortLabels = {
      'newest': 'Nouveautés',
      'popular': 'Popularité',
      'price_asc': 'Prix croissant',
      'price_desc': 'Prix décroissant',
    };

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showFilterSheet,
            icon: const Icon(Icons.tune_rounded),
            label: Text(
              activeFilterCount == 0
                  ? 'Filtrer'
                  : 'Filtres · $activeFilterCount',
            ),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              side: const BorderSide(color: Color(0xFFD9CFBF)),
              foregroundColor: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 10),
        PopupMenuButton<String>(
          tooltip: 'Trier les produits',
          initialValue: _sort,
          onSelected: (value) {
            setState(() {
              _sort = value;
              _page = 0;
              _loadProducts();
            });
          },
          itemBuilder: (context) => sortLabels.entries
              .map(
                (entry) => PopupMenuItem(
                  value: entry.key,
                  child: Row(
                    children: [
                      if (_sort == entry.key)
                        const Icon(Icons.check_rounded, size: 18)
                      else
                        const SizedBox(width: 18),
                      const SizedBox(width: 8),
                      Text(entry.value),
                    ],
                  ),
                ),
              )
              .toList(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E3D8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.swap_vert_rounded, color: AppColors.ink),
                const SizedBox(width: 6),
                Text(sortLabels[_sort] ?? 'Trier'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showFilterSheet() async {
    int? categoryId = _categoryId;
    int? governorateId = _governorateId;
    bool onlyAvailable = _onlyAvailable;
    final minimumPrice = TextEditingController(
      text: _minimumPriceController.text,
    );
    final maximumPrice = TextEditingController(
      text: _maximumPriceController.text,
    );

    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => FractionallySizedBox(
          heightFactor: 0.86,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                16 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4C9B8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Affiner la sélection',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Choisis une région, une catégorie ou ton budget.',
                      style: TextStyle(color: AppColors.mutedInk),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView(
                      children: [
                        FutureBuilder<List<Category>>(
                          future: _categories,
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return const Text('Catégories indisponibles.');
                            }
                            if (!snapshot.hasData) {
                              return const LinearProgressIndicator();
                            }
                            return DropdownButtonFormField<int?>(
                              key: ValueKey('sheet-category-$categoryId'),
                              initialValue: categoryId,
                              decoration: const InputDecoration(
                                labelText: 'Catégorie',
                              ),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text('Toutes les catégories'),
                                ),
                                ...snapshot.data!.map(
                                  (item) => DropdownMenuItem<int?>(
                                    value: item.id,
                                    child: Text(item.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setSheetState(() => categoryId = value),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        FutureBuilder<List<Governorate>>(
                          future: _governorates,
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return const Text('Régions indisponibles.');
                            }
                            if (!snapshot.hasData) {
                              return const LinearProgressIndicator();
                            }
                            return DropdownButtonFormField<int?>(
                              key: ValueKey('sheet-governorate-$governorateId'),
                              initialValue: governorateId,
                              decoration: const InputDecoration(
                                labelText: 'Gouvernorat',
                              ),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text('Tous les gouvernorats'),
                                ),
                                ...snapshot.data!.map(
                                  (item) => DropdownMenuItem<int?>(
                                    value: item.id,
                                    child: Text(item.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setSheetState(() => governorateId = value),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Budget (TND)',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: minimumPrice,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  hintText: 'Minimum',
                                  prefixIcon: Icon(Icons.south_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: maximumPrice,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  hintText: 'Maximum',
                                  prefixIcon: Icon(Icons.north_rounded),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: onlyAvailable,
                          title: const Text('Articles disponibles'),
                          onChanged: (value) =>
                              setSheetState(() => onlyAvailable = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setSheetState(() {
                          categoryId = null;
                          governorateId = null;
                          onlyAvailable = false;
                          minimumPrice.clear();
                          maximumPrice.clear();
                        }),
                        child: const Text('Réinitialiser'),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () {
                          final minValue = _parsePrice(minimumPrice.text);
                          final maxValue = _parsePrice(maximumPrice.text);
                          final hasInvalidMin =
                              minimumPrice.text.isNotEmpty && minValue == null;
                          final hasInvalidMax =
                              maximumPrice.text.isNotEmpty && maxValue == null;
                          if (hasInvalidMin ||
                              hasInvalidMax ||
                              (minValue != null &&
                                  maxValue != null &&
                                  minValue > maxValue)) {
                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                content: Text('Vérifie les montants saisis.'),
                              ),
                            );
                            return;
                          }
                          _categoryId = categoryId;
                          _governorateId = governorateId;
                          _onlyAvailable = onlyAvailable;
                          _minimumPriceController.text = minimumPrice.text;
                          _maximumPriceController.text = maximumPrice.text;
                          Navigator.pop(sheetContext, true);
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Voir les résultats'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    minimumPrice.dispose();
    maximumPrice.dispose();
    if (apply == true && mounted) {
      setState(() {
        _page = 0;
        _loadProducts();
      });
    }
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
