import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/catalog_page.dart';
import '../models/governorate.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/api_state_message.dart';
import '../widgets/product_grid.dart';

class GovernorateDetailScreen extends StatefulWidget {
  final int governorateId;
  final ValueChanged<Product> onOpenProduct;
  final VoidCallback onViewProducts;

  const GovernorateDetailScreen({
    super.key,
    required this.governorateId,
    required this.onOpenProduct,
    required this.onViewProducts,
  });

  @override
  State<GovernorateDetailScreen> createState() =>
      _GovernorateDetailScreenState();
}

class _GovernorateDetailScreenState extends State<GovernorateDetailScreen> {
  final _api = ApiService();
  late Future<Governorate> _governorate;
  late Future<CatalogPage> _products;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  void _loadContent() {
    _governorate = _api.getGovernorate(widget.governorateId);
    _products = _api.getProducts(
      governorateId: widget.governorateId,
      size: 4,
      sort: 'popular',
    );
  }

  void _retry() {
    setState(_loadContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Découvrir la région')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _buildGovernorate(),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Produits de la région',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onViewProducts,
                    child: const Text('Voir le catalogue'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildProducts(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGovernorate() {
    return FutureBuilder<Governorate>(
      future: _governorate,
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
        final governorate = snapshot.data!;
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [AppColors.ink, Color(0xFF245D6D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFFF0D5B2)),
              const SizedBox(height: 14),
              Text(
                governorate.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (governorate.isDemo) ...[
                const SizedBox(height: 8),
                const Text(
                  'Contenu de démonstration',
                  style: TextStyle(color: Color(0xFFF0D5B2), fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                governorate.culturalSummary ??
                    governorate.description ??
                    'La présentation culturelle de cette région sera ajoutée après vérification des sources.',
                style: const TextStyle(color: Colors.white, height: 1.5),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProducts() {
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
          return const Center(child: CircularProgressIndicator());
        }
        final products = snapshot.data!.products;
        if (products.isEmpty) {
          return const ApiStateMessage(
            message: 'Aucun produit n’est encore associé à cette région.',
          );
        }
        return ProductGrid(
          products: products,
          onProductTap: widget.onOpenProduct,
        );
      },
    );
  }
}
