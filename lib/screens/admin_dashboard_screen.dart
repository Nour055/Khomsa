import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../providers/khomsa_store_scope.dart';
import '../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _api = ApiService();
  String? _token;
  Future<Map<String, dynamic>>? _dashboard;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dashboard == null) {
      _token = KhomsaStoreScope.of(context).accessToken;
      _dashboard = _loadDashboard();
    }
  }

  Future<Map<String, dynamic>> _loadDashboard() {
    final token = _token;
    if (token == null) {
      return Future.error(
        Exception('Connecte-toi avec un compte administrateur.'),
      );
    }
    return _api.getAdminDashboard(token);
  }

  void _refresh() {
    setState(() => _dashboard = _loadDashboard());
  }

  Future<void> _runAction(Future<void> Function(String token) action) async {
    final token = _token;
    if (token == null) return;
    try {
      await action(token);
      if (mounted) _refresh();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = KhomsaStoreScope.of(context);
    if (!store.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Cet espace est réservé à l’administration.')),
      );
    }
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration Khomsa'),
          actions: [
            IconButton(
              tooltip: 'Actualiser',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              tooltip: 'Se déconnecter',
              onPressed: store.signOut,
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.space_dashboard_outlined), text: 'Aperçu'),
              Tab(icon: Icon(Icons.people_outline), text: 'Utilisateurs'),
              Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Commandes'),
            ],
          ),
        ),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _dashboard,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _refresh,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            return TabBarView(
              children: [
                _StatisticsTab(
                  statistics: Map<String, dynamic>.from(
                    data['statistics'] as Map,
                  ),
                ),
                _UsersTab(
                  users: List<Map<String, dynamic>>.from(
                    (data['users'] as List<dynamic>).map(
                      (user) => Map<String, dynamic>.from(user as Map),
                    ),
                  ),
                ),
                _OrdersTab(
                  orders: List<Map<String, dynamic>>.from(
                    (data['orders'] as List<dynamic>).map(
                      (order) => Map<String, dynamic>.from(order as Map),
                    ),
                  ),
                  onApprove: (id) =>
                      _runAction((token) => _api.approveAdminOrder(token, id)),
                  onArrived: (id) => _runAction(
                    (token) => _api.markAdminOrderArrived(token, id),
                  ),
                  onCancel: (id) =>
                      _runAction((token) => _api.cancelAdminOrder(token, id)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatisticsTab extends StatelessWidget {
  const _StatisticsTab({required this.statistics});
  final Map<String, dynamic> statistics;

  @override
  Widget build(BuildContext context) {
    final cards = <(String, String, IconData)>[
      ('Utilisateurs', 'totalUsers', Icons.people_outline),
      ('Visiteurs', 'visitors', Icons.travel_explore_outlined),
      ('Artisans', 'artisans', Icons.storefront_outlined),
      ('Articles', 'totalProducts', Icons.inventory_2_outlined),
      (
        'En attente artisans',
        'ordersWaitingForArtisans',
        Icons.hourglass_top_rounded,
      ),
      ('À approuver', 'ordersWaitingForAdmin', Icons.fact_check_outlined),
      ('En livraison', 'ordersInDelivery', Icons.local_shipping_outlined),
      ('Arrivées', 'arrivedOrders', Icons.check_circle_outline),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Vue d’ensemble', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: cards.map((card) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(card.$3, color: AppColors.olive),
                    Text(
                      '${statistics[card.$2] ?? 0}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      card.$1,
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({required this.users});
  final List<Map<String, dynamic>> users;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Center(child: Text('Aucun compte pour le moment.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(_roleIcon(user['role'] as String? ?? '')),
            ),
            title: Text(user['fullName'] as String? ?? 'Compte Khomsa'),
            subtitle: Text(
              [
                user['email'] as String? ?? '',
                if ((user['phone'] as String? ?? '').isNotEmpty)
                  user['phone'] as String,
              ].join(' · '),
            ),
            trailing: Text(_roleLabel(user['role'] as String? ?? '')),
          ),
        );
      },
    );
  }

  IconData _roleIcon(String role) => switch (role) {
    'ARTISAN' => Icons.storefront_outlined,
    'ADMIN' => Icons.admin_panel_settings_outlined,
    _ => Icons.person_outline,
  };

  String _roleLabel(String role) => switch (role) {
    'ARTISAN' => 'Artisan',
    'ADMIN' => 'Admin',
    _ => 'Visiteur',
  };
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.orders,
    required this.onApprove,
    required this.onArrived,
    required this.onCancel,
  });

  final List<Map<String, dynamic>> orders;
  final ValueChanged<int> onApprove;
  final ValueChanged<int> onArrived;
  final ValueChanged<int> onCancel;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const Center(child: Text('Aucune commande pour le moment.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final order = orders[index];
        final id = (order['id'] as num).toInt();
        final status = order['status'] as String? ?? '';
        final items = List<Map<String, dynamic>>.from(
          (order['items'] as List<dynamic>).map(
            (item) => Map<String, dynamic>.from(item as Map),
          ),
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
                      _statusLabel(status),
                      style: const TextStyle(
                        color: AppColors.olive,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${order['customerName']} · ${order['customerEmail']}',
                  style: const TextStyle(color: AppColors.mutedInk),
                ),
                const Divider(height: 22),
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
                        Text(
                          '${_availabilityLabel(item['availabilityStatus'] as String? ?? '')}${item['artisanName'] == null ? '' : ' · ${item['artisanName']}'}',
                          style: const TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
                if (status == 'a_valider_admin')
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () => onApprove(id),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Approuver et démarrer la livraison'),
                    ),
                  ),
                if (status == 'en_cours_livraison')
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () => onArrived(id),
                      icon: const Icon(Icons.inventory_outlined),
                      label: const Text('Marquer comme arrivée'),
                    ),
                  ),
                if (status == 'article_indisponible')
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => onCancel(id),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Annuler et restituer le stock'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _statusLabel(String status) => switch (status) {
    'en_attente_artisans' => 'En attente des artisans',
    'a_valider_admin' => 'À approuver',
    'article_indisponible' => 'Article indisponible',
    'en_cours_livraison' => 'En cours de livraison',
    'arrivee' => 'Arrivée',
    'annulee' => 'Annulée',
    _ => status,
  };

  String _availabilityLabel(String status) => switch (status) {
    'a_verifier' => 'À vérifier',
    'disponible' => 'Disponible',
    'indisponible' => 'Indisponible',
    _ => status,
  };
}
