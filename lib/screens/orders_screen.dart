import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  Future<List<Map<String, dynamic>>>? _orders;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orders ??= KhomsaStoreScope.of(context).loadOrders();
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
            itemBuilder: (context, index) => _OrderCard(order: orders[index]),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Map<String, dynamic> order;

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
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    'en_attente_artisans' => 'En attente des artisans',
    'a_valider_admin' => 'À valider par Khomsa',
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
