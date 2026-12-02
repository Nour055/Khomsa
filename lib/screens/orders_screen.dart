import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _api = ApiService();
  Future<List<Map<String, dynamic>>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orders ??= KhomsaStoreScope.of(context).loadOrders();
  }

  Future<void> _runOrderAction(int orderId, {required bool received}) async {
    final store = KhomsaStoreScope.of(context);
    final token = store.accessToken;
    if (token == null) return;
    try {
      if (received) {
        await _api.confirmOrderReceived(token, orderId);
      } else {
        await _api.cancelOrder(token, orderId);
      }
      if (!mounted) return;
      final updatedOrders = store.loadOrders();
      setState(() {
        _orders = updatedOrders;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _confirmCancel(int orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Annuler la commande ?'),
        content: const Text('Les quantités seront remises en stock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Garder la commande'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _runOrderAction(orderId, received: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(snapshot.error.toString()),
              ),
            );
          }
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return const Center(child: Text('Tu n’as pas encore de commande.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index];
              final orderId = (order['id'] as num).toInt();
              return _OrderCard(
                order: order,
                onCancel: () => _confirmCancel(orderId),
                onConfirmReceived: () =>
                    _runOrderAction(orderId, received: true),
              );
            },
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onCancel,
    required this.onConfirmReceived,
  });
  final Map<String, dynamic> order;
  final VoidCallback onCancel;
  final VoidCallback onConfirmReceived;

  @override
  Widget build(BuildContext context) {
    final items = List<Map<String, dynamic>>.from(
      order['items'] as List<dynamic>,
    );
    final createdAt = DateTime.tryParse(order['createdAt'] as String? ?? '');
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
                    'Commande n°${order['id']}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  _statusLabel(order['status'] as String? ?? ''),
                  style: const TextStyle(
                    color: AppColors.olive,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (createdAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${createdAt.toLocal().day.toString().padLeft(2, '0')}/${createdAt.toLocal().month.toString().padLeft(2, '0')}/${createdAt.toLocal().year}',
                  style: const TextStyle(color: AppColors.mutedInk),
                ),
              ),
            const Divider(height: 24),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item['quantity']} × ${item['productName']}',
                          ),
                        ),
                        Text(
                          '${(item['lineTotal'] as num).toStringAsFixed(2)} TND',
                        ),
                      ],
                    ),
                    if (item['availabilityStatus'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          _availabilityLabel(
                            item['availabilityStatus'] as String,
                          ),
                          style: const TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total : ${(order['total'] as num).toStringAsFixed(2)} TND',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.terracotta,
                ),
              ),
            ),
            if (order['status'] == 'en_cours_livraison' ||
                order['status'] == 'en_attente_artisans' ||
                order['status'] == 'article_indisponible') ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (order['status'] == 'en_cours_livraison')
                    FilledButton.tonalIcon(
                      onPressed: onConfirmReceived,
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Confirmer la réception'),
                    ),
                  if (order['status'] == 'en_attente_artisans' ||
                      order['status'] == 'article_indisponible')
                    TextButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Annuler la commande'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    'en_attente_artisans' => 'En attente des artisans',
    'article_indisponible' => 'Article indisponible',
    'en_cours_livraison' => 'En cours de livraison',
    'arrivee' => 'Arrivée',
    'annulee' => 'Annulée',
    _ => status,
  };

  String _availabilityLabel(String status) => switch (status) {
    'a_verifier' => 'Disponibilité à confirmer par l’artisan',
    'disponible' => 'Article confirmé disponible',
    'indisponible' => 'Article signalé indisponible',
    _ => status,
  };
}
