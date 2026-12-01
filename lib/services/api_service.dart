import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../core/constants/app_constants.dart';
import '../models/catalog_page.dart';
import '../models/category.dart';
import '../models/governorate.dart';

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
    final json = await _getJson('/api/categories');
    return (json as List<dynamic>)
        .map(
          (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<Governorate>> getGovernorates() async {
    final json = await _getJson('/api/governorates');
    return (json as List<dynamic>)
        .map(
          (item) =>
              Governorate.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<Governorate> getGovernorate(int id) async {
    final json = await _getJson('/api/governorates/$id');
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
    final json = await _getJson('/api/products', query: query);
    return CatalogPage.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<dynamic> _getJson(String path, {Map<String, String>? query}) async {
    final uri = _baseUri.replace(
      path: '${_baseUri.path}$path',
      queryParameters: query,
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);

    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(_messageFrom(body, response.statusCode));
      }
      return jsonDecode(body);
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
      return json['message'] as String? ?? 'La demande n’a pas abouti.';
    } on FormatException {
      return 'Le serveur n’a pas pu traiter la demande.';
    }
  }
}
