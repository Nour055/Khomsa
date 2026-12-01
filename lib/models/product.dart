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
  final String? imageCredit;
  final String? culturalSourceUrl;
  final bool isDemo;
  final bool available;
  final int? governorateId;
  final int? categoryId;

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
    this.imageCredit,
    this.culturalSourceUrl,
    this.isDemo = true,
    this.available = false,
    this.governorateId,
    this.categoryId,
  });

  bool get inStock => available && stock > 0;

  String get formattedPrice => '${price.toStringAsFixed(2)} TND';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': title,
      'description': description,
      'categoryName': category,
      'governorateName': origin,
      'culturalStory': culturalStory,
      'price': price,
      'rating': rating,
      'stock': stock,
      'imageUrl': thumbnail,
      'imageCredit': imageCredit,
      'culturalSourceUrl': culturalSourceUrl,
      'demo': isDemo,
      'available': available,
      'governorateId': governorateId,
      'categoryId': categoryId,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['name'] as String,
      description: json['description'] as String,
      category: json['categoryName'] as String? ?? 'Artisanat',
      origin: json['governorateName'] as String? ?? 'Tunisie',
      culturalStory: json['culturalStory'] as String? ?? '',
      culturalSourceUrl: json['culturalSourceUrl'] as String?,
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] as int? ?? 0,
      thumbnail: json['imageUrl'] as String?,
      imageCredit: json['imageCredit'] as String?,
      isDemo: json['demo'] as bool? ?? false,
      available: json['available'] as bool? ?? false,
      governorateId: json['governorateId'] as int?,
      categoryId: json['categoryId'] as int?,
    );
  }
}
