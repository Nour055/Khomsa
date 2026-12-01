import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'favorite_button.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final String category;
  final double price;
  final IconData icon;

  const ProductCard({
    super.key,
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 40, color: AppColors.terracotta),
          ),
          const SizedBox(width: 12),
          // Expanded : la Column prend toute la place restante
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(category, style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text(
                  '${price.toStringAsFixed(2)} DT',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.terracotta,
                  ),
                ),
              ],
            ),
          ),
          const FavoriteButton(),
        ],
      ),
    );
  }
}
