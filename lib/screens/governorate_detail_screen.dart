import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/catalog_page.dart';
import '../models/governorate.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/api_state_message.dart';
import '../widgets/governorate_image.dart';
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
          height: 205,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GovernorateImage(governorate: governorate),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xD9001720)],
                    stops: [0.25, 1],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GOUVERNORAT',
                      style: TextStyle(
                        color: Color(0xFFF0D5B2),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      governorate.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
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
            message: 'Aucun artisan ne propose encore de produit dans cette région.',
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
