class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final String origin;
  final String culturalStory;
  final double price;
  final double? rating;
  final int stock;
  final String? thumbnail;
  final bool isDemo;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.origin = 'Tunisie',
    this.culturalStory = '',
    required this.price,
    this.rating,
    this.stock = 0,
    this.thumbnail,
    this.isDemo = true,
  });

  bool get inStock => stock > 0;

  String get formattedPrice => '${price.toStringAsFixed(2)} DT';
}
