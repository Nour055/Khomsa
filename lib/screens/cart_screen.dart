import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/khomsa_store.dart';
import '../widgets/product_image.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onContinueShopping;

  const CartScreen({super.key, required this.onContinueShopping});

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon panier'),
        actions: [
          if (store.cartItems.isNotEmpty)
            IconButton(
              tooltip: 'Vider le panier',
              onPressed: () => _runStoreAction(context, store.clearCart),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: !store.isReady
          ? const Center(child: CircularProgressIndicator())
          : store.cartItems.isEmpty
          ? _EmptyCart(onContinueShopping: onContinueShopping)
          : _CartContents(
              store: store,
              onContinueShopping: onContinueShopping,
              onCheckout: () async {
                if (!store.isAuthenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Connecte-toi depuis l’onglet Profil pour valider une commande.',
                      ),
                    ),
                  );
                  return;
                }
                if (!store.isVisitor) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'La commande est réservée aux comptes visiteurs.',
                      ),
                    ),
                  );
                  return;
                }
                try {
                  final order = await store.createOrder();
                  if (!context.mounted) return;
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Commande effectuée'),
                      content: Text(
                        'L’équipe Khomsa est ravie de vous compter parmi nous. Nous vous contacterons pour le suivi de votre commande n°${order['id']}.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Terminé'),
                        ),
                      ],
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
    );
  }
}

class _EmptyCart extends StatelessWidget {
  final VoidCallback onContinueShopping;

  const _EmptyCart({required this.onContinueShopping});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 54,
              color: AppColors.olive,
            ),
            const SizedBox(height: 16),
            Text(
              'Ton panier est vide',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Les créations qui te plaisent apparaîtront ici.'),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onContinueShopping,
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Découvrir la boutique'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartContents extends StatelessWidget {
  final KhomsaStore store;
  final VoidCallback onContinueShopping;
  final VoidCallback onCheckout;

  const _CartContents({
    required this.store,
    required this.onContinueShopping,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: store.cartItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _CartLineTile(line: store.cartItems[index], store: store),
              ),
            ),
            _CartSummary(
              store: store,
              onContinueShopping: onContinueShopping,
              onCheckout: onCheckout,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  final CartLine line;
  final KhomsaStore store;

  const _CartLineTile({required this.line, required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              height: 82,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ProductImage(product: line.product),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line.product.origin,
                    style: const TextStyle(
                      color: AppColors.mutedInk,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${line.total.toStringAsFixed(2)} TND',
                    style: const TextStyle(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Diminuer la quantité',
                        visualDensity: VisualDensity.compact,
                        onPressed: line.quantity > 1
                            ? () => _runStoreAction(context, () async {
                                await store.changeQuantity(
                                  line.product.id,
                                  line.quantity - 1,
                                );
                              })
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${line.quantity}'),
                      IconButton(
                        tooltip: 'Augmenter la quantité',
                        visualDensity: VisualDensity.compact,
                        onPressed: line.quantity < line.product.stock
                            ? () => _runStoreAction(context, () async {
                                await store.changeQuantity(
                                  line.product.id,
                                  line.quantity + 1,
                                );
                              })
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Text(
                      'Stock disponible : ${line.product.stock}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Supprimer du panier',
              onPressed: () => _runStoreAction(
                context,
                () => store.removeFromCart(line.product.id),
              ),
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.terracotta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _runStoreAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _CartSummary extends StatelessWidget {
  final KhomsaStore store;
  final VoidCallback onContinueShopping;
  final VoidCallback onCheckout;

  const _CartSummary({
    required this.store,
    required this.onContinueShopping,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: Color(0xFFE5DED1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('${store.articleCount} article(s)')),
              Text(
                '${store.cartTotal.toStringAsFixed(2)} TND',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.terracotta,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Prix et stock simulés pour le projet. Aucune livraison ni aucun paiement ne sont inclus.',
            style: TextStyle(
              color: AppColors.mutedInk,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onCheckout,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Valider la commande de démonstration'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onContinueShopping,
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Continuer la découverte'),
          ),
        ],
      ),
    );
  }
}
