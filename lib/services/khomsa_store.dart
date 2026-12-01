import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CartLine {
  final Product product;
  final int quantity;

  const CartLine({required this.product, required this.quantity});

  double get total => product.price * quantity;

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };
}

enum AddToCartResult { added, unavailable, quantityLimit, notReady }

class KhomsaStore extends ChangeNotifier {
  static const _cartKey = 'khomsa_cart_v1';
  static const _favoritesKey = 'khomsa_favorites_v1';

  final Map<int, CartLine> _cart = {};
  final Map<int, Product> _favorites = {};
  SharedPreferences? _preferences;
  Future<void> _pendingSave = Future<void>.value();
  bool _isReady = false;

  bool get isReady => _isReady;
  List<CartLine> get cartItems => List.unmodifiable(_cart.values);
  List<Product> get favoriteProducts => List.unmodifiable(_favorites.values);
  int get articleCount =>
      _cart.values.fold(0, (sum, line) => sum + line.quantity);
  double get cartTotal => _cart.values.fold(0, (sum, line) => sum + line.total);

  bool isFavorite(int productId) => _favorites.containsKey(productId);

  Future<void> load() async {
    try {
      _preferences = await SharedPreferences.getInstance();
      _readCart(_preferences!.getString(_cartKey));
      _readFavorites(_preferences!.getString(_favoritesKey));
    } catch (_) {
      _preferences = null;
    }
    _isReady = true;
    notifyListeners();
  }

  AddToCartResult addToCart(Product product) {
    if (!_isReady) return AddToCartResult.notReady;
    if (product.isDemo || !product.inStock) {
      return AddToCartResult.unavailable;
    }

    final currentQuantity = _cart[product.id]?.quantity ?? 0;
    if (currentQuantity >= product.stock) {
      return AddToCartResult.quantityLimit;
    }

    _cart[product.id] = CartLine(
      product: product,
      quantity: currentQuantity + 1,
    );
    notifyListeners();
    _save();
    return AddToCartResult.added;
  }

  bool changeQuantity(int productId, int quantity) {
    final line = _cart[productId];
    if (line == null || quantity < 1 || quantity > line.product.stock) {
      return false;
    }
    _cart[productId] = CartLine(product: line.product, quantity: quantity);
    notifyListeners();
    _save();
    return true;
  }

  void removeFromCart(int productId) {
    if (_cart.remove(productId) == null) return;
    notifyListeners();
    _save();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart.clear();
    notifyListeners();
    _save();
  }

  bool toggleFavorite(Product product) {
    if (_favorites.containsKey(product.id)) {
      _favorites.remove(product.id);
    } else {
      _favorites[product.id] = product;
    }
    notifyListeners();
    _save();
    return _favorites.containsKey(product.id);
  }

  void _readCart(String? savedCart) {
    if (savedCart == null) return;
    try {
      final rows = jsonDecode(savedCart) as List<dynamic>;
      for (final row in rows) {
        final data = Map<String, dynamic>.from(row as Map);
        final product = Product.fromJson(
          Map<String, dynamic>.from(data['product'] as Map),
        );
        final quantity = data['quantity'] as int;
        if (!product.isDemo && quantity > 0 && quantity <= product.stock) {
          _cart[product.id] = CartLine(product: product, quantity: quantity);
        }
      }
    } catch (_) {
      _cart.clear();
    }
  }

  void _readFavorites(String? savedFavorites) {
    if (savedFavorites == null) return;
    try {
      final rows = jsonDecode(savedFavorites) as List<dynamic>;
      for (final row in rows) {
        final product = Product.fromJson(Map<String, dynamic>.from(row as Map));
        _favorites[product.id] = product;
      }
    } catch (_) {
      _favorites.clear();
    }
  }

  Future<void> flush() => _pendingSave;

  void _save() {
    final preferences = _preferences;
    if (preferences == null) return;

    final cartJson = jsonEncode(
      _cart.values.map((line) => line.toJson()).toList(),
    );
    final favoritesJson = jsonEncode(
      _favorites.values.map((product) => product.toJson()).toList(),
    );
    _pendingSave = _pendingSave
        .then((_) async {
          await preferences.setString(_cartKey, cartJson);
          await preferences.setString(_favoritesKey, favoritesJson);
        })
        .catchError((Object _) {});
  }
}
