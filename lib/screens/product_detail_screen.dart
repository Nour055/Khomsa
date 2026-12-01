import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/catalog_page.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/khomsa_store.dart';
import '../services/api_service.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/product_grid.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final VoidCallback onOpenCart;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onOpenCart,
  });

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du produit'),
        actions: [FavoriteButton(product: product)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 270,
                  child: ProductImage(product: product),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.terracotta,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      product.origin,
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (product.isDemo)
                    const Chip(
                      label: Text('Démonstration'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(product.category)),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: Icon(
                    product.isDemo
                        ? Icons.info_outline_rounded
                        : product.inStock
                        ? Icons.check_circle_outline_rounded
                        : Icons.remove_circle_outline_rounded,
                  ),
                  label: Text(
                    product.isDemo
                        ? product.inStock
                              ? 'Disponible — prix simulé'
                              : 'Fiche de démonstration'
                        : product.inStock
                        ? 'Disponible'
                        : 'Indisponible',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  color: AppColors.terracotta,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text(product.description),
              const SizedBox(height: 22),
              _StoryCard(story: product.culturalStory),
              const SizedBox(height: 16),
              if (product.culturalSourceUrl != null) ...[
                const Text(
                  'Source culturelle',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  product.culturalSourceUrl!,
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              if (product.imageCredit != null) ...[
                const Text(
                  'Crédit photo',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  product.imageCredit!,
                  style: const TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              if (product.isDemo)
                const Text(
                  'Fiche de projet universitaire : l’objet artisanal et son histoire sont documentés, mais le prix et le stock sont simulés. Aucune vente réelle n’est effectuée.',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              if (product.governorateId != null) ...[
                const SizedBox(height: 24),
                const Text(
                  'À découvrir dans la même région',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _SimilarProducts(
                  product: product,
                  onProductTap: (similar) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailScreen(
                          product: similar,
                          onOpenCart: onOpenCart,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: FilledButton.icon(
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text(
            store.isArtisan ? 'Réservé aux visiteurs' : 'Ajouter au panier',
          ),
          onPressed: !product.inStock || store.isArtisan
              ? null
              : () async {
                  try {
                    final result = await store.addToCart(product);
                    if (!context.mounted) return;
                    final message = switch (result) {
                      AddToCartResult.added => 'Produit ajouté au panier.',
                      AddToCartResult.unavailable =>
                        'Ce produit n’est pas disponible.',
                      AddToCartResult.quantityLimit =>
                        'La quantité en stock est déjà dans ton panier.',
                      AddToCartResult.notReady =>
                        'Le panier se prépare. Réessaie dans un instant.',
                    };
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        action: result == AddToCartResult.added
                            ? SnackBarAction(
                                label: 'Voir mon panier',
                                onPressed: onOpenCart,
                              )
                            : null,
                      ),
                    );
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.toString())));
                    }
                  }
                },
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  final String story;

  const _StoryCard({required this.story});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E5D8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_stories_outlined, color: AppColors.olive),
              SizedBox(width: 9),
              Text(
                'L’histoire du savoir-faire',
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            story,
            style: const TextStyle(color: AppColors.ink, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _SimilarProducts extends StatefulWidget {
  final Product product;
  final ValueChanged<Product> onProductTap;

  const _SimilarProducts({required this.product, required this.onProductTap});

  @override
  State<_SimilarProducts> createState() => _SimilarProductsState();
}

class _SimilarProductsState extends State<_SimilarProducts> {
  final _api = ApiService();
  late Future<CatalogPage> _products;

  @override
  void initState() {
    super.initState();
    _products = _api.getProducts(
      governorateId: widget.product.governorateId,
      size: 4,
      sort: 'popular',
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CatalogPage>(
      future: _products,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final similar = snapshot.data!.products
            .where((item) => item.id != widget.product.id)
            .toList();
        if (similar.isEmpty) return const SizedBox.shrink();
        return ProductGrid(
          products: similar,
          onProductTap: widget.onProductTap,
        );
      },
    );
  }
}
