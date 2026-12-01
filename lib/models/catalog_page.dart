import 'product.dart';

class CatalogPage {
  final List<Product> products;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  const CatalogPage({
    required this.products,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory CatalogPage.fromJson(Map<String, dynamic> json) {
    final rows = json['products'] as List<dynamic>? ?? const [];
    return CatalogPage(
      products: rows
          .map((row) => Product.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList(),
      page: json['page'] as int? ?? 0,
      size: json['size'] as int? ?? rows.length,
      totalElements: json['totalElements'] as int? ?? rows.length,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }
}
