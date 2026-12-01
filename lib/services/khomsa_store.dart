import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import 'api_service.dart';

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

enum AddToCartResult {
  added,
  authenticationRequired,
  visitorRequired,
  unavailable,
  quantityLimit,
  notReady,
}

class KhomsaStore extends ChangeNotifier {
  static const _cartKey = 'khomsa_cart_v1';
  static const _favoritesKey = 'khomsa_favorites_v1';
  static const _tokenKey = 'khomsa_session_token_v1';
  static const _userKey = 'khomsa_user_v1';

  KhomsaStore({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;
  final Map<int, CartLine> _cart = {};
  final Map<int, Product> _favorites = {};
  final List<Map<String, dynamic>> _orders = [];
  SharedPreferences? _preferences;
  Future<void> _pendingSave = Future<void>.value();
  bool _isReady = false;
  String? _token;
  Map<String, dynamic>? _user;
  String? _syncMessage;

  bool get isReady => _isReady;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isArtisan => _user?['role'] == 'ARTISAN';
  bool get isVisitor => _user?['role'] == 'VISITEUR';
  bool get isAdmin => _user?['role'] == 'ADMIN';
  String? get accessToken => _token;
  Map<String, dynamic>? get currentUser =>
      _user == null ? null : Map.unmodifiable(_user!);
  String? get syncMessage => _syncMessage;
  List<CartLine> get cartItems => List.unmodifiable(_cart.values);
  List<Product> get favoriteProducts => List.unmodifiable(_favorites.values);
  List<Map<String, dynamic>> get orders => List.unmodifiable(_orders);
  int get articleCount =>
      _cart.values.fold(0, (sum, line) => sum + line.quantity);
  double get cartTotal => _cart.values.fold(0, (sum, line) => sum + line.total);
  bool isFavorite(int productId) => _favorites.containsKey(productId);

  Future<void> load() async {
    try {
      _preferences = await SharedPreferences.getInstance();
      _readCart(_preferences!.getString(_cartKey));
      _readFavorites(_preferences!.getString(_favoritesKey));
      _token = _preferences!.getString(_tokenKey);
      final savedUser = _preferences!.getString(_userKey);
      if (savedUser != null) {
        _user = Map<String, dynamic>.from(jsonDecode(savedUser) as Map);
      }
      if (_token != null) {
        try {
          _user = await _api.getProfile(_token!);
          await _refreshRemoteData();
        } catch (error) {
          _syncMessage = error.toString();
        }
      }
    } catch (_) {
      _preferences = null;
    }
    _isReady = true;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    final session = await _api.login(email: email, password: password);
    await _activateSession(session);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required String role,
    String? artisanLocation,
  }) async {
    final session = await _api.register(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      role: role,
      artisanLocation: artisanLocation,
    );
    await _activateSession(session);
  }

  Future<void> _activateSession(Map<String, dynamic> session) async {
    final user = Map<String, dynamic>.from(session['user'] as Map);
    final artisanSession = user['role'] == 'ARTISAN';
    final localCart = artisanSession
        ? <CartLine>[]
        : List<CartLine>.of(_cart.values);
    final localFavorites = artisanSession
        ? <Product>[]
        : List<Product>.of(_favorites.values);
    _token = session['token'] as String;
    _user = user;
    await _preferences?.setString(_tokenKey, _token!);
    await _preferences?.setString(_userKey, jsonEncode(_user));
    if (isArtisan) {
      _cart.clear();
      _favorites.clear();
      await _save();
      notifyListeners();
      return;
    }
    await _refreshRemoteData();

    for (final line in localCart) {
      final existing = _cart[line.product.id]?.quantity ?? 0;
      final quantity = (existing + line.quantity)
          .clamp(1, line.product.stock)
          .toInt();
      if (existing == 0) {
        await _api.addCartItem(_token!, line.product.id, quantity);
      } else if (quantity > existing) {
        await _api.updateCartItem(_token!, line.product.id, quantity);
      }
    }
    for (final product in localFavorites) {
      if (!_favorites.containsKey(product.id)) {
        await _api.addFavorite(_token!, product.id);
      }
    }
    await _refreshRemoteData();
    _syncMessage = null;
    await _save();
    notifyListeners();
  }

  Future<void> signOut() async {
    final token = _token;
    if (token != null) {
      try {
        await _api.logout(token);
      } catch (_) {}
    }
    _token = null;
    _user = null;
    _cart.clear();
    _favorites.clear();
    _orders.clear();
    await _preferences?.remove(_tokenKey);
    await _preferences?.remove(_userKey);
    await _save();
    notifyListeners();
  }

  Future<void> updateProfile({required String fullName, String? phone}) async {
    final token = _requireToken();
    _user = await _api.updateProfile(token, fullName: fullName, phone: phone);
    await _preferences?.setString(_userKey, jsonEncode(_user));
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> loadOrders() async {
    if (!isVisitor) {
      throw const ApiException(
        'L’historique de commandes est réservé aux visiteurs.',
      );
    }
    final token = _requireToken();
    final rows = await _api.getOrders(token);
    _orders
      ..clear()
      ..addAll(rows.map((row) => Map<String, dynamic>.from(row as Map)));
    notifyListeners();
    return orders;
  }

  Future<Map<String, dynamic>> createOrder() async {
    if (!isVisitor) {
      throw const ApiException('Seul un compte visiteur peut passer commande.');
    }
    final token = _requireToken();
    final order = await _api.createOrder(token);
    _cart.clear();
    _orders.insert(0, order);
    await _save();
    notifyListeners();
    return order;
  }

  Future<AddToCartResult> addToCart(Product product) async {
    if (!_isReady) return AddToCartResult.notReady;
    if (!isAuthenticated) return AddToCartResult.authenticationRequired;
    if (!isVisitor) return AddToCartResult.visitorRequired;
    if (!product.inStock) return AddToCartResult.unavailable;
    final currentQuantity = _cart[product.id]?.quantity ?? 0;
    if (currentQuantity >= product.stock) return AddToCartResult.quantityLimit;
    final nextQuantity = currentQuantity + 1;
    _cart[product.id] = CartLine(product: product, quantity: nextQuantity);
    await _save();
    notifyListeners();
    final token = _token;
    if (token != null && isVisitor) {
      final response = currentQuantity == 0
          ? await _api.addCartItem(token, product.id, 1)
          : await _api.updateCartItem(token, product.id, nextQuantity);
      _applyRemoteCart(response);
      await _save();
      notifyListeners();
    }
    return AddToCartResult.added;
  }

  Future<bool> changeQuantity(int productId, int quantity) async {
    final line = _cart[productId];
    if (line == null || quantity < 1 || quantity > line.product.stock) {
      return false;
    }
    _cart[productId] = CartLine(product: line.product, quantity: quantity);
    await _save();
    notifyListeners();
    if (_token != null && isVisitor) {
      _applyRemoteCart(await _api.updateCartItem(_token!, productId, quantity));
      await _save();
      notifyListeners();
    }
    return true;
  }

  Future<void> removeFromCart(int productId) async {
    if (_cart.remove(productId) == null) return;
    await _save();
    notifyListeners();
    if (_token != null && isVisitor) {
      _applyRemoteCart(await _api.removeCartItem(_token!, productId));
      await _save();
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    if (_cart.isEmpty) return;
    _cart.clear();
    await _save();
    notifyListeners();
    if (_token != null && isVisitor) {
      _applyRemoteCart(await _api.clearCart(_token!));
      await _save();
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(Product product) async {
    if (isArtisan) return false;
    final adding = !_favorites.containsKey(product.id);
    if (adding) {
      _favorites[product.id] = product;
    } else {
      _favorites.remove(product.id);
    }
    await _save();
    notifyListeners();
    if (_token != null && isVisitor) {
      final rows = adding
          ? await _api.addFavorite(_token!, product.id)
          : await _api.removeFavorite(_token!, product.id);
      _applyRemoteFavorites(rows);
      await _save();
      notifyListeners();
    }
    return _favorites.containsKey(product.id);
  }

  Future<void> _refreshRemoteData() async {
    final token = _token;
    if (token == null || !isVisitor) return;
    final values = await Future.wait([
      _api.getCart(token),
      _api.getFavorites(token),
    ]);
    _applyRemoteCart(values[0] as Map<String, dynamic>);
    _applyRemoteFavorites(values[1] as List<dynamic>);
  }

  void _applyRemoteCart(Map<String, dynamic> response) {
    _cart.clear();
    for (final row in response['items'] as List<dynamic>) {
      final item = Map<String, dynamic>.from(row as Map);
      final product = Product.fromJson(
        Map<String, dynamic>.from(item['product'] as Map),
      );
      _cart[product.id] = CartLine(
        product: product,
        quantity: item['quantity'] as int,
      );
    }
  }

  void _applyRemoteFavorites(List<dynamic> rows) {
    _favorites
      ..clear()
      ..addEntries(
        rows.map((row) {
          final product = Product.fromJson(
            Map<String, dynamic>.from(row as Map),
          );
          return MapEntry(product.id, product);
        }),
      );
  }

  String _requireToken() {
    final token = _token;
    if (token == null) throw const ApiException('Connecte-toi pour continuer.');
    return token;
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
        if (product.inStock && quantity > 0 && quantity <= product.stock) {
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

  Future<void> _save() async {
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
    await _pendingSave;
  }
}
