import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:khomsa_mobile/models/catalog_page.dart';
import 'package:khomsa_mobile/models/category.dart';
import 'package:khomsa_mobile/models/governorate.dart';
import 'package:khomsa_mobile/services/api_service.dart';

Future<HttpServer> startServer(
  Future<void> Function(HttpRequest request) handleRequest,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen(handleRequest);
  return server;
}

void sendJson(HttpRequest request, Object body, {int statusCode = 200}) {
  request.response
    ..statusCode = statusCode
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
  request.response.close();
}

void main() {
  test(
    'lit les catégories et gouvernorats depuis les routes prévues',
    () async {
      final server = await startServer((request) async {
        if (request.uri.path == '/api/categories') {
          sendJson(request, [
            {'id': 1, 'name': 'Poterie et céramique'},
          ]);
        } else if (request.uri.path == '/api/governorates') {
          sendJson(request, [
            {
              'id': 20,
              'name': 'Sousse',
              'slug': 'sousse',
              'culturalSummary': 'Patrimoine du Sahel',
              'demo': true,
            },
          ]);
        } else {
          sendJson(request, {'message': 'Route introuvable'}, statusCode: 404);
        }
      });
      addTearDown(() => server.close(force: true));
      final api = ApiService(
        baseUri: Uri(scheme: 'http', host: '127.0.0.1', port: server.port),
      );

      final categories = await api.getCategories();
      final governorates = await api.getGovernorates();

      expect(categories.single, isA<Category>());
      expect(categories.single.name, 'Poterie et céramique');
      expect(governorates.single, isA<Governorate>());
      expect(governorates.single.name, 'Sousse');
      expect(governorates.single.isDemo, isTrue);
    },
  );

  test('envoie ensemble recherche, région, catégorie et pagination', () async {
    late Uri receivedUri;
    final server = await startServer((request) async {
      receivedUri = request.uri;
      sendJson(request, {
        'products': [
          {
            'id': 1,
            'name': 'Vase de Nabeul',
            'description': 'Poterie artisanale',
            'price': 12.5,
            'imageUrl': null,
            'culturalStory': 'Savoir-faire local',
            'demo': false,
            'available': true,
            'stock': 3,
            'governorateId': 16,
            'governorateName': 'Nabeul',
            'categoryId': 1,
            'categoryName': 'Poterie et céramique',
          },
        ],
        'page': 0,
        'size': 1,
        'totalElements': 1,
        'totalPages': 1,
      });
    });
    addTearDown(() => server.close(force: true));
    final api = ApiService(
      baseUri: Uri(scheme: 'http', host: '127.0.0.1', port: server.port),
    );

    final page = await api.getProducts(
      search: 'poterie',
      governorateId: 16,
      categoryId: 1,
      minimumPrice: 10,
      maximumPrice: 20,
      available: true,
      sort: 'price_asc',
      page: 0,
      size: 1,
    );

    expect(page, isA<CatalogPage>());
    expect(page.products.single.title, 'Vase de Nabeul');
    expect(page.products.single.inStock, isTrue);
    expect(receivedUri.path, '/api/products');
    expect(receivedUri.queryParameters['q'], 'poterie');
    expect(receivedUri.queryParameters['governorateId'], '16');
    expect(receivedUri.queryParameters['categoryId'], '1');
    expect(receivedUri.queryParameters['minPrice'], '10.0');
    expect(receivedUri.queryParameters['maxPrice'], '20.0');
    expect(receivedUri.queryParameters['available'], 'true');
    expect(receivedUri.queryParameters['sort'], 'price_asc');
    expect(receivedUri.queryParameters['size'], '1');
  });

  test('traduit une panne serveur en message français', () async {
    final server = await startServer((request) async {
      sendJson(request, {
        'status': 'error',
        'code': 502,
        'message': 'Application failed to respond',
      }, statusCode: 502);
    });
    addTearDown(() => server.close(force: true));
    final api = ApiService(
      baseUri: Uri(scheme: 'http', host: '127.0.0.1', port: server.port),
    );

    await expectLater(
      api.getCategories(),
      throwsA(
        isA<ApiException>().having(
          (exception) => exception.message,
          'message',
          contains('temporairement indisponible'),
        ),
      ),
    );
  });
}
