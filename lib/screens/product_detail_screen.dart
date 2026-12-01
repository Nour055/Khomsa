import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/product.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du produit'),
        actions: const [FavoriteButton()],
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
              if (product.isDemo)
                const Text(
                  'Cette fiche est un exemple de démonstration. Le produit, son prix et son stock ne sont pas proposés à la vente.',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: FilledButton.icon(
          icon: const Icon(Icons.shopping_bag_outlined),
          label: const Text('Ajouter au panier'),
          onPressed: product.isDemo || !product.inStock
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Le panier sera disponible dans une prochaine étape.',
                      ),
                    ),
                  );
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
