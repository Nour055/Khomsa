import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import '../widgets/api_state_message.dart';
import '../widgets/product_grid.dart';

class FavoritesScreen extends StatelessWidget {
  final ValueChanged<Product> onOpenProduct;
  final VoidCallback onContinueShopping;

  const FavoritesScreen({
    super.key,
    required this.onOpenProduct,
    required this.onContinueShopping,
  });

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: !store.isReady
          ? const Center(child: CircularProgressIndicator())
          : store.favoriteProducts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 48,
                      color: AppColors.olive,
                    ),
                    const SizedBox(height: 14),
                    const Text('Aucun favori pour le moment.'),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: onContinueShopping,
                      child: const Text('Explorer les créations'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ProductGrid(
                  products: store.favoriteProducts,
                  onProductTap: onOpenProduct,
                ),
                const SizedBox(height: 14),
                const ApiStateMessage(
                  message: 'Tes favoris sont enregistrés sur cet appareil.',
                ),
              ],
            ),
    );
  }
}
