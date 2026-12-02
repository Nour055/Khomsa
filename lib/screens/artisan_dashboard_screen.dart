import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';
import '../widgets/product_image.dart';
import 'artisan_product_form_screen.dart';

class ArtisanDashboardScreen extends StatefulWidget {
  const ArtisanDashboardScreen({super.key});

  @override
  State<ArtisanDashboardScreen> createState() => _ArtisanDashboardScreenState();
}

class _ArtisanDashboardScreenState extends State<ArtisanDashboardScreen> {
  final _api = ApiService();
  String? _token;
  Future<List<Product>>? _products;
  Future<List<Map<String, dynamic>>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_products == null) {
      _token = KhomsaStoreScope.of(context).accessToken;
      _reload();
    }
  }

  void _reload() {
    final token = _token;
    if (token == null) return;
    setState(() {
      _products = _api.getArtisanProducts(token);
      _orders = _api.getArtisanOrders(token);
    });
  }

  Future<void> _startDelivery(int orderId) async {
    final token = _token;
    if (token == null) return;
    try {
      await _api.startArtisanOrderDelivery(token, orderId);
      if (mounted) _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _openProductForm() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const ArtisanProductFormScreen()),
    );
    if (created == true && mounted) _reload();
  }

  Future<void> _editProduct(Product product) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ArtisanProductFormScreen(product: product),
      ),
    );
    if (saved == true && mounted) _reload();
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet article ?'),
        content: Text('« ${product.title} » sera retiré de ta boutique.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    final token = _token;
    if (confirmed != true || token == null) return;
    try {
      await _api.deleteArtisanProduct(token, product.id);
      if (mounted) _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Espace artisan'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Mes articles'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Commandes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MyProductsTab(
              future: _products,
              onRefresh: _reload,
              onAdd: _openProductForm,
              onEdit: _editProduct,
              onDelete: _deleteProduct,
            ),
            _MyOrdersTab(
              future: _orders,
              onRefresh: _reload,
              onStartDelivery: _startDelivery,
            ),
          ],
        ),
      ),
    );
  }
}

class _MyProductsTab extends StatelessWidget {
  const _MyProductsTab({
    required this.future,
    required this.onRefresh,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });
  final Future<List<Product>>? future;
  final VoidCallback onRefresh;
  final VoidCallback onAdd;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _LoadError(
            message: snapshot.error.toString(),
            onRetry: onRefresh,
          );
        }
        final products = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: () async => onRefresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Ajouter un article'),
              ),
              const SizedBox(height: 14),
              if (products.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Tes articles apparaîtront ici.'),
                ),
              ...products.map(
                (product) => Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: SizedBox(
                      width: 54,
                      height: 54,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: ProductImage(product: product),
                      ),
                    ),
                    title: Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('${product.formattedPrice} · Stock : ${product.stock}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') onEdit(product);
                        if (action == 'delete') onDelete(product);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Modifier')),
                        PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MyOrdersTab extends StatelessWidget {
  const _MyOrdersTab({
    required this.future,
    required this.onRefresh,
    required this.onStartDelivery,
  });
  final Future<List<Map<String, dynamic>>>? future;
  final VoidCallback onRefresh;
  final Future<void> Function(int orderId) onStartDelivery;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _LoadError(
            message: snapshot.error.toString(),
            onRetry: onRefresh,
          );
        }
        final lines = snapshot.data ?? [];
        final orders = <int, List<Map<String, dynamic>>>{};
        for (final line in lines) {
          final id = (line['orderId'] as num).toInt();
          orders.putIfAbsent(id, () => []).add(line);
        }
        if (orders.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Les commandes de tes articles apparaîtront ici.'),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => onRefresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final id = orders.keys.elementAt(index);
              final orderLines = orders[id]!;
              final first = orderLines.first;
              final lineTotal = orderLines.fold<double>(
                0,
                (sum, line) => sum + (line['lineTotal'] as num).toDouble(),
              );
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Commande n°$id',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            _status(first['status'] as String? ?? ''),
                            style: const TextStyle(
                              color: AppColors.olive,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Client : ${first['customerName']} · ${first['customerEmail']}',
                        style: const TextStyle(color: AppColors.mutedInk),
                      ),
                      const Divider(height: 22),
                      ...orderLines.map(
                        (line) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${line['quantity']} × ${line['productName']}',
                                    ),
                                  ),
                                  Text(
                                    '${(line['lineTotal'] as num).toStringAsFixed(2)} TND',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Total de tes articles : ${lineTotal.toStringAsFixed(2)} TND',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.terracotta,
                          ),
                        ),
                      ),
                      if (first['status'] == 'en_attente_artisans' &&
                          orderLines.any((line) =>
                              line['availabilityStatus'] == 'a_verifier')) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => onStartDelivery(id),
                            icon: const Icon(Icons.local_shipping_outlined),
                            label: const Text('Confirmer mes articles et lancer la livraison'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _status(String status) => switch (status) {
    'en_attente_artisans' => 'En cours de traitement',
    'article_indisponible' => 'Commande à vérifier',
    'en_cours_livraison' => 'En cours de livraison',
    'arrivee' => 'Arrivée',
    'annulee' => 'Annulée',
    _ => status,
  };

}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}
