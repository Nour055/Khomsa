import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/product.dart';

IconData iconForCategory(String category) {
  if (category.toLowerCase().contains('poterie')) return Icons.soup_kitchen;
  if (category.toLowerCase().contains('céramique')) return Icons.grid_4x4;
  if (category.toLowerCase().contains('tissage')) {
    return Icons.dashboard_customize;
  }
  if (category.toLowerCase().contains('bijou')) return Icons.auto_awesome;
  return Icons.handyman_outlined;
}

class ProductImage extends StatelessWidget {
  final Product product;

  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0E3D0), Color(0xFFE8D4BB)],
        ),
      ),
      child: product.thumbnail == null || product.thumbnail!.isEmpty
          ? Center(
              child: Icon(
                iconForCategory(product.category),
                size: 48,
                color: AppColors.terracotta,
              ),
            )
          : Image.network(
              product.thumbnail!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Center(
                child: Icon(
                  iconForCategory(product.category),
                  size: 48,
                  color: AppColors.terracotta,
                ),
              ),
            ),
    );
  }
}
