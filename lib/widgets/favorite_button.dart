import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/product.dart';
import '../providers/khomsa_store_scope.dart';

class FavoriteButton extends StatefulWidget {
  final Product? product;

  const FavoriteButton({super.key, this.product});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _temporaryFavorite = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final store = product == null ? null : KhomsaStoreScope.of(context);
    if (store?.isArtisan == true) return const SizedBox.shrink();
    final isFavorite = product == null
        ? _temporaryFavorite
        : store!.isFavorite(product.id);

    return IconButton(
      tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? AppColors.terracotta : AppColors.mutedInk,
      ),
      onPressed: () async {
        if (product == null) {
          setState(() => _temporaryFavorite = !_temporaryFavorite);
        } else {
          try {
            await store!.toggleFavorite(product);
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.toString())));
            }
          }
        }
      },
    );
  }
}
