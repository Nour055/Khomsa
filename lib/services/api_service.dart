import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/constants/app_constants.dart';
import '../models/catalog_page.dart';
import '../models/category.dart';
import '../models/governorate.dart';
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  final Uri _baseUri;
  ApiService({Uri? baseUri}) : _baseUri = baseUri ?? Uri.parse(apiBaseUrl);

  Future<List<Category>> getCategories() async {
    final json = await _requestJson('GET', '/api/categories');
    return (json as List<dynamic>)
        .map(
          (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<Governorate>> getGovernorates() async {
    final json = await _requestJson('GET', '/api/governorates');
    return (json as List<dynamic>)
        .map(
          (item) =>
              Governorate.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<Governorate> getGovernorate(int id) async {
    final json = await _requestJson('GET', '/api/governorates/$id');
    return Governorate.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<CatalogPage> getProducts({
    String? search,
    int? governorateId,
    int? categoryId,
    double? minimumPrice,
    double? maximumPrice,
    bool? available,
    String sort = 'newest',
    int page = 0,
    int size = 20,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'size': '$size',
      'sort': sort,
      if (search != null && search.trim().isNotEmpty) 'q': search.trim(),
      if (governorateId != null) 'governorateId': '$governorateId',
      if (categoryId != null) 'categoryId': '$categoryId',
      if (minimumPrice != null) 'minPrice': '$minimumPrice',
      if (maximumPrice != null) 'maxPrice': '$maximumPrice',
      if (available != null) 'available': '$available',
    };
    final json = await _requestJson('GET', '/api/products', query: query);
    return CatalogPage.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required String role,
    String? artisanLocation,
  }) async => Map<String, dynamic>.from(
    await _requestJson(
          'POST',
          '/api/auth/register',
          body: {
            'fullName': fullName,
            'email': email,
            'password': password,
            'phone': phone,
            'role': role,
            'artisanLocation': artisanLocation,
          },
        )
        as Map,
  );

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async => Map<String, dynamic>.from(
    await _requestJson(
          'POST',
          '/api/auth/login',
          body: {'email': email, 'password': password},
        )
        as Map,
  );

  Future<Map<String, dynamic>> getProfile(String token) async =>
      Map<String, dynamic>.from(
        await _requestJson('GET', '/api/auth/me', token: token) as Map,
      );

  Future<Map<String, dynamic>> updateProfile(
    String token, {
    required String fullName,
    String? phone,
  }) async => Map<String, dynamic>.from(
    await _requestJson(
          'PATCH',
          '/api/auth/me',
          token: token,
          body: {'fullName': fullName, 'phone': phone},
        )
        as Map,
  );

  Future<void> logout(String token) async {
    await _requestJson('POST', '/api/auth/logout', token: token);
  }

  Future<Map<String, dynamic>> getCart(String token) async =>
      Map<String, dynamic>.from(
        await _requestJson('GET', '/api/cart', token: token) as Map,
      );

  Future<Map<String, dynamic>> addCartItem(
    String token,
    int productId,
    int quantity,
  ) async => Map<String, dynamic>.from(
    await _requestJson(
          'POST',
          '/api/cart/items',
          token: token,
          body: {'productId': productId, 'quantity': quantity},
        )
        as Map,
  );

  Future<Map<String, dynamic>> updateCartItem(
    String token,
    int productId,
    int quantity,
  ) async => Map<String, dynamic>.from(
    await _requestJson(
          'PATCH',
          '/api/cart/items/$productId',
          token: token,
          body: {'quantity': quantity},
        )
        as Map,
  );

  Future<Map<String, dynamic>> removeCartItem(
    String token,
    int productId,
  ) async => Map<String, dynamic>.from(
    await _requestJson('DELETE', '/api/cart/items/$productId', token: token)
        as Map,
  );

  Future<Map<String, dynamic>> clearCart(String token) async =>
      Map<String, dynamic>.from(
        await _requestJson('DELETE', '/api/cart', token: token) as Map,
      );

  Future<List<dynamic>> getFavorites(String token) async => List<dynamic>.from(
    await _requestJson('GET', '/api/favorites', token: token) as List,
  );

  Future<List<dynamic>> addFavorite(String token, int productId) async =>
      List<dynamic>.from(
        await _requestJson(
              'POST',
              '/api/favorites',
              token: token,
              body: {'productId': productId},
            )
            as List,
      );

  Future<List<dynamic>> removeFavorite(String token, int productId) async =>
      List<dynamic>.from(
        await _requestJson('DELETE', '/api/favorites/$productId', token: token)
            as List,
      );

  Future<Map<String, dynamic>> createOrder(String token) async =>
      Map<String, dynamic>.from(
        await _requestJson('POST', '/api/orders', token: token) as Map,
      );

  Future<List<dynamic>> getOrders(String token) async => List<dynamic>.from(
    await _requestJson('GET', '/api/orders', token: token) as List,
  );

  Future<List<Product>> getArtisanProducts(String token) async =>
      (await _requestJson('GET', '/api/artisan/products', token: token)
              as List<dynamic>)
          .map((row) => Product.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();

  Future<Product> addArtisanProduct(
    String token,
    Map<String, dynamic> product,
  ) async => Product.fromJson(
    Map<String, dynamic>.from(
      await _requestJson(
            'POST',
            '/api/artisan/products',
            token: token,
            body: product,
          )
          as Map,
    ),
  );

  Future<Product> updateArtisanProduct(
    String token,
    int productId,
    Map<String, dynamic> product,
  ) async => Product.fromJson(
    Map<String, dynamic>.from(
      await _requestJson(
            'PUT',
            '/api/artisan/products/$productId',
            token: token,
            body: product,
          )
          as Map,
    ),
  );

  Future<void> deleteArtisanProduct(String token, int productId) async {
    await _requestJson('DELETE', '/api/artisan/products/$productId', token: token);
  }

  Future<Category> addArtisanCategory(String token, String name) async =>
      Category.fromJson(
        Map<String, dynamic>.from(
          await _requestJson(
                'POST',
                '/api/artisan/categories',
                token: token,
                body: {'name': name},
              )
              as Map,
        ),
      );

  Future<List<Map<String, dynamic>>> getArtisanOrders(String token) async =>
      (await _requestJson('GET', '/api/artisan/orders', token: token)
              as List<dynamic>)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();

  Future<void> startArtisanOrderDelivery(String token, int orderId) async {
    await _requestJson(
      'POST',
      '/api/artisan/orders/$orderId/delivery',
      token: token,
    );
  }

  Future<void> confirmOrderReceived(String token, int orderId) async {
    await _requestJson('POST', '/api/orders/$orderId/received', token: token);
  }

  Future<void> cancelOrder(String token, int orderId) async {
    await _requestJson('POST', '/api/orders/$orderId/cancel', token: token);
  }

  Future<dynamic> _requestJson(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = _baseUri.replace(
      path: '${_baseUri.path}$path',
      queryParameters: query,
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client
          .openUrl(method, uri)
          .timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final responseBody = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(_messageFrom(responseBody, response.statusCode));
      }
      if (responseBody.isEmpty) return null;
      return jsonDecode(responseBody);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre. Réessaie dans un instant.',
      );
    } on SocketException {
      throw const ApiException(
        'Connexion impossible au serveur. Vérifie ta connexion Internet.',
      );
    } on IOException {
      throw const ApiException(
        'La connexion sécurisée au serveur a échoué. Réessaie plus tard.',
      );
    } on FormatException {
      throw const ApiException('La réponse du serveur est illisible.');
    } catch (_) {
      throw const ApiException(
        'Les données reçues ne peuvent pas être affichées pour le moment.',
      );
    } finally {
      client.close(force: true);
    }
  }

  String _messageFrom(String body, int statusCode) {
    if (statusCode >= 500) {
      return 'Le service Khomsa est temporairement indisponible. Réessaie dans un instant.';
    }
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['message'] as String? ??
          'La demande n’a pas abouti (erreur $statusCode).';
    } on FormatException {
      return statusCode >= 500
          ? 'Le service Khomsa est temporairement indisponible. Réessaie dans un instant.'
          : 'Le serveur n’a pas pu traiter la demande.';
    }
  }
}
